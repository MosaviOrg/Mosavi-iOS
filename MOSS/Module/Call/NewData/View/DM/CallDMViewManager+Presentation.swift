//
//  CallDMViewManager+Presentation.swift
//  MOSS
//

import Foundation
import MossKit
import SnapKit

// MARK: - Page Presentation

extension CallDMViewManager {
    /// Shows the current online incoming call; a new incoming call replaces the old popup instance.
    func showIncoming(metadata: ChatCallMetadataProtocol?, isVideo: Bool, showsPopup: Bool = true) {
        clear()

        self.metadata = metadata
        self.isVideo = isVideo
        // A system incoming call only prepares display data; the App call window is created after the answer succeeds.
        guard showsPopup else {
            return
        }

        let window = windowCoordinator.ensureWindow()
        let popupView = makeWaitingPopup(in: window)
        window.currentView = popupView
        self.popupView = popupView
        isShowingPopup = true
    }

    /// Shows the full-screen page and syncs the independent preview toggle; reuses the current window to support the failure page redial handover.
    func showWaitingFullScreen(enableVideoPreview: Bool) {
        let window = windowCoordinator.ensureWindow()

        // The preview toggle determines the initial camera state; an existing page keeps its instance and only syncs the toggle that changed.
        if mainView == nil {
            let mainView = CallingMainView(
                selfIsCaller: selfIsCaller,
                initIsVideo: enableVideoPreview,
                metadata: metadata
            )
            mainView.delegate = self
            let mainViewController = CallingMainViewController(callingMainView: mainView)
            window.rootViewController = mainViewController
            self.mainViewController = mainViewController
            self.mainView = mainView
            isCameraEnabled = enableVideoPreview
        } else if enableVideoPreview != isCameraEnabled {
            mainView?.controlView.cameraEnable = enableVideoPreview
            mainView?.waitingBackView?.updateCameraPreview(
                enabled: enableVideoPreview,
                cameraPosition: cameraPosition
            )
            isCameraEnabled = enableVideoPreview
        }

        popupView?.isHidden = true
        callingPopupView?.isHidden = true
        window.currentView = mainView
        mainView?.isHidden = false
        isShowingPopup = false
        if isAccepting {
            mainView?.controlView.startAcceptingAnimation()
        }
    }

    /// Switches between full-screen and popup display according to the current call phase.
    func switchDisplayMode() {
        if isShowingPopup {
            showFullScreen()
        } else if isConnected {
            showCallingPopup()
        } else {
            showWaitingPopup()
        }
    }

    /// Shows the full-screen page and binds video tracks only on the full-screen page.
    func showFullScreen() {
        showWaitingFullScreen(enableVideoPreview: isCameraEnabled)
        callingPopupView?.updateRemoteVideo(source: nil)
        renderVideoTracks()
        // Enable the timer after track rebinding completes, to judge by the restored main picture state.
        mainView?.setControlAutoHideActive(isConnected)
    }

    // MARK: - View Helpers

    /// Creates the waiting popup and sets up the delegate and layout; display state is handled by the caller.
    private func makeWaitingPopup(in window: CallingFloatWindow) -> CallWaitingPopupView {
        let popupView = CallWaitingPopupView(
            selfIsCaller: selfIsCaller,
            isVideoCall: isVideo,
            metadata: metadata
        )
        popupView.delegate = self
        window.addSubview(popupView)
        popupView.snp.makeConstraints { make in
            let topPadding = SAFE_AREA_INSETS.top + ChatCallBaseUI.Popup.topPadding
            make.top.equalToSuperview().offset(topPadding)
            make.left.right.equalToSuperview().inset(ChatCallBaseUI.Popup.lrPadding)
            make.height.equalTo(ChatCallBaseUI.Popup.height)
        }
        return popupView
    }

    /// Shows the current call waiting popup and keeps the current answer animation state.
    private func showWaitingPopup() {
        guard let window = windowCoordinator.window else {
            return
        }
        mainView?.setControlAutoHideActive(false)
        if popupView == nil {
            popupView = makeWaitingPopup(in: window)
        }
        mainView?.isHidden = true
        popupView?.isHidden = false
        callingPopupView?.isHidden = true
        window.currentView = popupView
        isShowingPopup = true
        if isAccepting {
            popupView?.startAcceptingAnimation()
        }
    }

    /// Shows the in-call popup and migrates the remote video track from the full-screen page to the popup.
    private func showCallingPopup() {
        guard let window = windowCoordinator.window else {
            return
        }
        // Pause the timer before hiding the full-screen page; the operation layer state is not changed while the popup is shown.
        mainView?.setControlAutoHideActive(false)
        if callingPopupView == nil {
            let popupView = CallingPopupView(metadata: metadata)
            popupView.delegate = self
            window.addSubview(popupView)
            callingPopupView = popupView
        }
        mainView?.callingBackView?.updateRemoteVideo(source: nil)
        mainView?.isHidden = true
        popupView?.isHidden = true
        callingPopupView?.isHidden = false
        callingPopupView?.updateRemoteVideo(source: remoteVideoSource)
        window.currentView = callingPopupView
        if let popupCenter = CallingPopupView.callingPopupCenter {
            callingPopupView?.center = popupCenter
        } else {
            callingPopupView?.top = SAFE_AREA_INSETS.top
            callingPopupView?.right = SCREEN_WIDTH - ChatCallBaseUI.Calling.lrPadding
        }
        isShowingPopup = true
    }

    /// Binds local and remote video tracks according to the current full-screen or popup state.
    func renderVideoTracks() {
        // The waiting page's video source is handled by updateWaitingVideo according to this device's session phase.
        guard isConnected else {
            return
        }
        let isMirrored = cameraPosition == .front
        let displayedLocalSource = isCameraEnabled ? localVideoSource : nil
        mainView?.callingBackView?.updateLocalVideo(source: displayedLocalSource, isMirrored: isMirrored)
        if isShowingPopup {
            mainView?.callingBackView?.updateRemoteVideo(source: nil)
            callingPopupView?.updateRemoteVideo(source: remoteVideoSource)
        } else {
            callingPopupView?.updateRemoteVideo(source: nil)
            mainView?.callingBackView?.updateRemoteVideo(source: remoteVideoSource)
        }
    }
}
