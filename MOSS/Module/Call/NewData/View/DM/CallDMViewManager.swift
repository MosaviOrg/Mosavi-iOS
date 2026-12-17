//
//  CallDMViewManager.swift
//  MOSS
//

import Foundation
import MossKit
import MossClientDB

/// Waiting, in-call and popup display shared by DM caller and callee.
@MainActor
final class CallDMViewManager: CallSessionPresenting {
    /// Session controller delegate that receives UI actions.
    weak var delegate: CallSessionPresentingDelegate?
    /// Holds the current incoming call window and the transition snapshot handed over with the failure page.
    let windowCoordinator = CallWindowTransitionCoordinator()
    /// The incoming call popup currently shown.
    var popupView: CallWaitingPopupView?
    /// The full-screen page controller for the current call while waiting or after connecting.
    var mainViewController: CallingMainViewController?
    /// The full-screen page for the current call while waiting or after connecting.
    var mainView: CallingMainView?
    /// The popup that shows remote video during a call.
    var callingPopupView: CallingPopupView?
    /// Display data of the current incoming call user.
    var metadata: ChatCallMetadataProtocol?
    /// Whether the current incoming call is a video call.
    var isVideo = false
    /// Whether the current page is the caller.
    private(set) var selfIsCaller = false
    /// Whether the current answer action has been submitted.
    private(set) var isAccepting = false
    /// The user's current camera target toggle; controls the independent preview before joining and Stream video display after joining.
    var isCameraEnabled = false
    /// Whether the current page has entered the in-call state.
    private(set) var isConnected = false
    /// Whether a popup is currently shown instead of the full-screen page.
    var isShowingPopup = true
    /// The current local Stream video source.
    private(set) var localVideoSource: StreamCallVideoSource?
    /// The current remote Stream video source.
    private(set) var remoteVideoSource: StreamCallVideoSource?
    /// The current local camera orientation.
    private(set) var cameraPosition: CallCameraPosition = .front

    // MARK: - CallSessionPresenting

    /// Locks the answer action and keeps the loading animation of the current answer button.
    func beginAccepting() {
        isAccepting = true
        popupView?.startAcceptingAnimation()
        mainView?.controlView.startAcceptingAnimation()
    }

    /// The incoming call entry saves the default camera state; on first entering the full-screen waiting page, the preview is enabled according to the call type.
    func showIncoming(context: CallSessionContext, members: [CallActiveMember], showsPopup: Bool) {
        selfIsCaller = false
        let metadata = context.peerPubkey.flatMap { UserMetadataOpr.shared.find(pubkey: $0) }
        showIncoming(metadata: metadata, isVideo: context.isVideo, showsPopup: showsPopup)
        // The inner showIncoming clears old state first, so the default value must be written after the cleanup finishes.
        isCameraEnabled = context.mediaSettings.cameraEnabled
    }

    /// Shown before the caller's request, and after the callee answers successfully; uses the call type from the request and the response respectively.
    func showJoining(context: CallSessionContext, members: [CallActiveMember]) {
        selfIsCaller = context.role == .caller
        metadata = context.peerPubkey.flatMap { UserMetadataOpr.shared.find(pubkey: $0) }
        isVideo = context.isVideo
        // When the incoming snapshot and the API response types differ, rebuild the waiting page that has not started timing, to avoid caching the old type.
        if let mainView, mainView.initIsVideo != context.isVideo {
            mainView.waitingBackView?.updateCameraPreview(enabled: false, cameraPosition: cameraPosition)
            mainView.removeFromSuperview()
            self.mainView = nil
            mainViewController = nil
        }
        popupView?.removeFromSuperview()
        popupView = nil
        showWaitingFullScreen(enableVideoPreview: context.mediaSettings.cameraEnabled)
        if !selfIsCaller {
            beginAccepting()
        }
        updateMediaControls(context.mediaSettings)
    }

    /// Picks the peer's video from the in-room members, and keeps their chat profile after they leave.
    func updateRoom(_ room: CallRoomMembers, context: CallSessionContext, localSource: StreamCallVideoSource?) {
        localVideoSource = localSource
        remoteVideoSource = room.participants.values.lazy
            .filter { $0.userPubkey != context.localPubkey }
            .min { $0.sessionID < $1.sessionID }?.videoSource
        updateWaitingVideo(localPhase: context.localPhase)
        renderVideoTracks()
    }

    /// The DM page has no group member picker entry.
    func updateInviteAvailability() {
    }

    /// Shows the call page after connecting, starting the timer only once.
    func showConnected() {
        guard !isConnected, let mainView else {
            CallELog("CallDMViewManager ignored repeated or unavailable connected view")
            return
        }
        // Restore full screen first, then set up the call background; creating the background stops the waiting page's independent capture.
        isConnected = true
        isAccepting = false
        showFullScreen()
        mainView.beginCalling()
        // Bind the cached track after the call background is set up, to ensure the first video update has a usable container.
        renderVideoTracks()
    }

    /// Stops and clears the current call page timer.
    func stopDuration() {
        mainView?.navigationBar.stopAndClearTimer()
    }

    /// Syncs the current audio/video settings to the call page.
    func updateMediaControls(_ settings: CallMediaSettings) {
        mainView?.controlView.microEnable = settings.microphoneEnabled
        mainView?.controlView.cameraEnable = settings.cameraEnabled
        mainView?.controlView.audioDevice = settings.audioDevice
        mainView?.navigationBar.cameraButton.isHidden = !settings.cameraEnabled
        // Save the page's camera target; the preview and SDK tracks are then updated together by the following updateRoom according to the phase.
        cameraPosition = settings.cameraPosition
        isCameraEnabled = settings.cameraEnabled
        renderVideoTracks()
    }

    /// Removes the current incoming call popup and releases the independent window.
    func clear() {
        stopDuration()
        mainView?.stopControlAutoHide()
        // Close the waiting page's independent capture; the window may have been handed to the failure page, so only the original page's media is cleaned up here.
        mainView?.waitingBackView?.updateCameraPreview(enabled: false, cameraPosition: cameraPosition)
        mainView?.callingBackView?.updateLocalVideo(source: nil, isMirrored: false)
        mainView?.callingBackView?.updateRemoteVideo(source: nil)
        mainView?.removeFromSuperview()
        mainView = nil
        mainViewController = nil
        popupView?.removeFromSuperview()
        popupView = nil
        callingPopupView?.updateRemoteVideo(source: nil)
        callingPopupView?.removeFromSuperview()
        callingPopupView = nil
        // After the page and media are unbound, release in one place the window still held by the current Presenter.
        windowCoordinator.reset()
        metadata = nil
        isVideo = false
        isAccepting = false
        isCameraEnabled = false
        isConnected = false
        isShowingPopup = true
        localVideoSource = nil
        remoteVideoSource = nil
        cameraPosition = .front
    }

    /// Uses the Session's local phase directly to switch between the independent preview and Stream video, without caching the joined state.
    private func updateWaitingVideo(localPhase: CallLocalPhase) {
        if localPhase.allowsMediaControl {
            mainView?.waitingBackView?.updateStreamVideo(
                source: localVideoSource,
                cameraEnabled: isCameraEnabled,
                cameraPosition: cameraPosition
            )
        } else {
            mainView?.waitingBackView?.updateCameraPreview(
                enabled: isCameraEnabled,
                cameraPosition: cameraPosition
            )
        }
    }
}
