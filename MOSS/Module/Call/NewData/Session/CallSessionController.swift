//
//  CallSessionController.swift
//  MOSS
//

import Foundation
import MossClientNet
import MossClientDB
import MossNostrKit
import UIKit

/// Manages the call flow; the state, resources and tasks to be cancelled for each call are kept in the Runtime.
/// For the main flow read +Outgoing / +Incoming → +Media → +Ending in order.
/// This file provides session creation, result ownership validation, final cleanup and page action entry points.
@MainActor
final class CallSessionController {
    /// External state and group presentation notifications.
    weak var delegate: CallSessionControllerDelegate?
    /// The only current local call.
    private(set) var runtime: CallSessionRuntime?
    /// Read-only local state exposed externally.
    var context: CallSessionContext? { runtime?.context }
    /// Derives the external call state from the current Runtime phase; no Runtime means idle.
    var status: CallStatus { context?.localPhase.callStatus ?? .free }
    /// The account key this Controller fixedly uses; updated on account switch by replacing the whole Controller.
    let keyPair: KeyPair
    /// HTTP service created with the current account key; the account does not switch before the Controller is replaced.
    let apiService: MossApiService
    /// Derives the account identity directly from the current account key, so identity does not depend on internal properties of the HTTP service.
    var localPubkey: String { keyPair.publicKeyHex }
    /// State store exclusive to the current account, so HTTP responses and async signaling share the same version line.
    let stateStore = CallStateStore()
    /// Whether the current Controller still belongs to a valid account context; after an account switch old recovery results must not be applied.
    private(set) var isAccountContextActive = true
    /// During the active-calls API batch application, group presentation callbacks are deferred and the final data is published together afterwards.
    var isApplyingRecoverySnapshots = false
    /// The current call ringtone; when connected, the audio session is kept for Stream to use.
    let ringtonePlayer = CallRingtonePlayer()
    /// Absolute deadlines for the current incoming ring, this device joining, and the caller ringback before connecting.
    let deadlineScheduler = CallDeadlineScheduler()
    /// Reports and manages the current account's system calls, with a lifecycle matching this Controller.
    let systemCallManager = CallSystemCallManager()
    /// Short background time to complete media leave after ending the system call.
    var systemCallEndingTask: UIBackgroundTaskIdentifier = .invalid
    /// The DM caller failure display is independent of the Runtime and does not occupy the media session after failure.
    var outgoingFailure: CallOutgoingFailure?
    /// The DM failure window; button events are validated and orchestrated by this Controller.
    let outgoingFailurePresenter = CallOutgoingFailurePresenter()

    /// Fixes the current account key and creates the corresponding HTTP service and system call manager.
    init(keyPair: KeyPair) {
        self.keyPair = keyPair
        apiService = MossApiService(keyPair: keyPair)
        systemCallManager.delegate = self
        outgoingFailurePresenter.onClose = { [weak self] id in self?.closeOutgoingFailure(id: id) }
        outgoingFailurePresenter.onRetry = { [weak self] id in self?.retryOutgoingFailure(id: id) }
    }

    // MARK: - State Store

    /// Hands the full server snapshot to the current account's state store and returns the version check result.
    func applySnapshot(_ snapshot: CallSnapshot) -> CallStateStore.ApplyResult {
        stateStore.apply(snapshot)
    }

    /// Returns the currently joinable call snapshot of the specified group, so the Service does not read the Controller's state store directly.
    func joinableGroupSnapshot(groupID: String) -> CallSnapshot? {
        stateStore.joinableGroupSnapshot(groupID: groupID)
    }

    // MARK: - Account Lifecycle

    /// Invalidates the current account context, and cleans up the Session and all system call records before releasing the Controller.
    func invalidateAccountContext() {
        isAccountContextActive = false
        reset()
        // The current account's CallKit records must not enter the next Controller; end the records normally first, then detach the system event callbacks.
        systemCallManager.endAll()
        systemCallManager.delegate = nil
    }

    // MARK: - Session Creation

    /// Creates the Runtime; the chat type only selects the profile and page, and the common flow is shared.
    @discardableResult
    func beginSession(_ context: CallSessionContext) -> CallSessionRuntime {
        let presenter: any CallSessionPresenting
        switch context.chatType {
        case .group: presenter = CallGroupViewManager()
        default: presenter = CallDMViewManager()
        }
        let current = CallSessionRuntime(context: context, presenter: presenter)
        current.media.delegate = self
        presenter.delegate = self
        runtime = current
        publishTransition(from: nil, to: context)
        return current
    }

    // MARK: - Callback Ownership

    /// Checks whether it is still the current call and the call has not entered the end flow.
    /// The user may hang up or a new incoming call may arrive during await, so recheck after returning.
    func isCurrent(_ current: CallSessionRuntime) -> Bool {
        runtime === current && current.context.localPhase != .ending
    }

    /// Page callbacks only accept the currently shown instance.
    func isCurrentView(_ view: any CallSessionPresenting) -> Bool {
        guard let current = runtime else {
            return false
        }
        return current.presenter === view && current.context.localPhase != .ending
    }

    // MARK: - Final Cleanup and State Publishing

    /// Fully resets the failure display and the current session without sending the end-call API; to notify the server, enter through endCurrentCall in +Ending.
    func reset() {
        // The failure page exists independently, so its state and window must be cleared first even when the Runtime is nil.
        clearOutgoingFailurePresentation()
        guard let current = runtime else {
            return
        }
        resetRuntime(current)
    }

    /// Only cleans up the resources and state of the specified session; the calling flow decides the lifecycle of the failure display.
    func resetRuntime(_ current: CallSessionRuntime) {
        // A normal end needs to clean up the ending session; the instance check prevents an old flow from cleaning up a new Runtime after takeover.
        guard runtime === current else {
            return
        }
        // Keep the original cleanup and notification order; release the current session before the state notification, allowing a new call to take over.
        let previous = current.context
        current.cancelOperations()
        deadlineScheduler.cancelAll()
        ringtonePlayer.stop()
        current.presenter.delegate = nil
        current.presenter.clear()
        current.media.cleanup()
        if let callID = previous.callID {
            endSystemCall(callID: callID)
        }
        runtime = nil
        publishTransition(from: previous, to: nil)
        publishGroupPresentationIfChanged()
        endSystemCallEndingTask()
    }

    /// Updates state and notifies changes, without cleaning up resources here.
    func replaceContext(with context: CallSessionContext) {
        guard let current = runtime, current.context.localSessionID == context.localSessionID else {
            return
        }
        let previous = current.context
        current.context = context
        publishTransition(from: previous, to: context)
    }

    /// Updates this device's phase.
    func transition(to phase: CallLocalPhase) {
        guard var current = context else {
            return
        }
        current.localPhase = phase
        replaceContext(with: current)
    }

    /// Logs on phase change, and notifies when the external call state changes.
    private func publishTransition(from previous: CallSessionContext?, to next: CallSessionContext?) {
        let oldPhase = previous?.localPhase ?? .idle
        let newPhase = next?.localPhase ?? .idle
        if oldPhase != newPhase {
            let id = next?.localSessionID ?? previous?.localSessionID
            CallDLog(
                "CallSessionController phase: \(oldPhase) -> \(newPhase), session: \(id?.uuidString ?? "none"), call: \(next?.callID ?? previous?.callID ?? "none")"
            )
        }
        let oldStatus = oldPhase.callStatus
        let newStatus = newPhase.callStatus
        if oldStatus != newStatus {
            delegate?.callSessionController(self, didChangeStatusFrom: oldStatus, to: newStatus)
        }
    }
}

extension CallSessionController: CallSessionPresentingDelegate {
    /// Enters the common answer flow after validating page ownership.
    func callViewDidRequestAccept(_ view: any CallSessionPresenting) {
        guard isCurrentView(view) else {
            return
        }
        acceptIncoming()
    }

    /// The end action of the current page uses the unified active end.
    func callViewDidRequestEnd(_ view: any CallSessionPresenting) {
        guard isCurrentView(view) else {
            return
        }
        endCurrentCall(reason: .userRequested)
    }

    /// Hands the microphone action to the current session.
    func callView(_ view: any CallSessionPresenting, setMicrophone enabled: Bool) {
        guard isCurrentView(view) else {
            return
        }
        setMicrophoneEnabled(enabled)
    }

    /// Handles the camera toggle and required permissions.
    func callView(_ view: any CallSessionPresenting, setCamera enabled: Bool) {
        guard isCurrentView(view) else {
            return
        }
        setCameraEnabled(enabled)
    }

    /// Forwards the camera orientation action of the current page.
    func callViewDidSwitchCamera(_ view: any CallSessionPresenting) {
        guard isCurrentView(view) else {
            return
        }
        switchCameraPosition()
    }

    /// Forwards the built-in audio output action of the current page.
    func callViewDidSwitchAudio(_ view: any CallSessionPresenting) {
        guard isCurrentView(view) else {
            return
        }
        toggleBuiltInAudioDevice()
    }

    /// After the page is created, syncs the current session's media settings.
    func callViewDidShowFullScreen(_ view: any CallSessionPresenting) {
        guard isCurrentView(view), let settings = context?.mediaSettings else {
            return
        }
        view.updateMediaControls(settings)
    }

    /// Only handles the invitation list submitted by the currently shown instance.
    func callView(_ view: any CallSessionPresenting, invite pubkeys: [String]) {
        guard isCurrentView(view) else {
            return
        }
        inviteGroupMembers(pubkeys)
    }
}
