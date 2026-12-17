//
//  StreamCallMediaController+Lifecycle.swift
//  MOSS
//

import MossClientUI
import Foundation
import MossKit
import StreamVideo
import UIKit

@MainActor
extension StreamCallMediaController {
    // MARK: - Leaving and Cleanup

    /// Starts Stream leave; after callEnded is received, disconnects the client and notifies the Session.
    func leave() {
        guard !isLeaving else {
            return
        }
        CallILog("StreamCallMediaController leave requested, streamCID: \(call?.cId ?? "none")")
        isLeaving = true
        // On active leave, turn off proximity sensing immediately without waiting for SDK wrap-up.
        UIDevice.current.isProximityMonitoringEnabled = false
        guard let currentCall = call else {
            // Before the Stream Call is created there is no callEnded notification, so run the common wrap-up asynchronously to avoid re-entering the Session within the call stack.
            completeLeave()
            return
        }
        currentCall.leave()
    }

    /// Cancels subscriptions and asynchronously releases the Stream connection; late results are intercepted by isClosed and the Runtime identity together.
    func cleanup() {
        guard !isClosed else {
            return
        }
        // Clear the Delegate first, so that after the fallback leave of a direct reset completes it cannot call back into a released Session Runtime.
        delegate = nil
        if !isLeaving {
            leave()
        }
        isClosed = true
        cancellables.removeAll()
        stopObservingAudioRoute()
        call = nil
        resetMediaState()
    }

    /// Disconnects the current client and clears local references when joining fails.
    func disconnectCurrentClient() async {
        // If leave has already started, keep waiting for callEnded and do not clean up early in the join failure branch.
        if isLeaving {
            return
        }
        let currentClient = streamVideo
        stopObservingCallEnded()
        cancellables.removeAll()
        call = nil
        streamVideo = nil
        resetMediaState()
        await currentClient?.disconnect()
    }

    // MARK: - Leave Notification

    /// Registers a single SDK leave-completed notification for the already created Call, shared by active and passive leave.
    /// Keeps the Controller until the notification arrives, so that the failure page releasing the Runtime first does not prevent wrap-up from continuing.
    func startObservingCallEnded(for call: Call) {
        stopObservingCallEnded()
        callEndedObserver = NotificationCenter.default.addObserver(
            forName: Notification.Name(CallNotification.callEnded),
            object: call,
            queue: .main
        ) { [self] _ in
            // The NotificationCenter closure does not inherit MainActor isolation; return to the media state queue through a MainActor Task.
            Task { @MainActor [self] in
                self.handleCallEnded()
            }
        }
    }

    /// Removes the leave-completed observer of the current Call; called when joining fails or leave completes.
    /// After a direct cleanup starts leave, the observer is still kept until the notification arrives.
    private func stopObservingCallEnded() {
        guard let callEndedObserver else {
            return
        }
        NotificationCenter.default.removeObserver(callEndedObserver)
        self.callEndedObserver = nil
    }

    /// The SDK has finished the state-machine leave; enter the client disconnect flow in one place. Passive leave also marks lifecycle state here.
    private func handleCallEnded() {
        // After the network is down longer than the configured time, Stream writes NetworkNotAvailable and then sends the same callEnded notification.
        // Reading the error before the Call reference is cleared distinguishes a network timeout without maintaining extra local state for the end reason.
        let isDisconnectionTimeout = call?.state.disconnectionError is ClientError.NetworkNotAvailable
        CallILog(
            "StreamCallMediaController received callEnded, streamCID: \(call?.cId ?? "none"), " +
                "isDisconnectionTimeout: \(isDisconnectionTimeout)"
        )
        // If joining has not completed and the Session has not actively left, the join failure path handles disconnecting, to avoid cleaning up the client twice with the catch.
        guard isLeaving || isJoined else {
            return
        }
        if isDisconnectionTimeout {
            // The call window is hidden in the later reset; attaching the Toast to the App's main page keeps it visible after cleanup.
            MSAlert.showToast(
                from: UIApplication.mainWindow()?.rootViewController,
                title: "call_timeout_retry_tip".localized
            )
        }
        if !isLeaving {
            isLeaving = true
            // SDK passive leave also needs to turn off proximity sensing.
            UIDevice.current.isProximityMonitoringEnabled = false
        }
        completeLeave()
    }

    // MARK: - Leave Wrap-up

    /// Runs leave wrap-up only once; after the client finishes disconnecting, updates state and notifies the Session if still valid.
    private func completeLeave() {
        guard !hasStartedLeaveCompletion else {
            return
        }
        hasStartedLeaveCompletion = true
        stopObservingCallEnded()
        // Keep the Controller and client until wrap-up completes, so that releasing the Runtime does not interrupt cleanup.
        let currentClient = streamVideo

        Task { @MainActor [self, currentClient] in
            await currentClient?.disconnect()
            self.streamVideo = nil
            self.resetMediaState()
            self.hasCompletedLeave = true
            CallILog("StreamCallMediaController left Stream call")
            guard !self.isClosed else {
                return
            }
            self.delegate?.streamCallMediaControllerDidLeaveCall(self)
        }
    }
}
