//
//  CallDMViewManager+Delegate.swift
//  MOSS
//

import Foundation

extension CallDMViewManager: @MainActor CallWaitingPopupViewDelegate {
    /// Tapping the incoming call popup switches to the callee's full-screen waiting page.
    func waitingPopupDidTapped() {
        // Returning to full screen reuses the preview toggle, to avoid enabling the camera again by the initial call type.
        showWaitingFullScreen(enableVideoPreview: isCameraEnabled)
        delegate?.callViewDidShowFullScreen(self)
    }

    /// Hands the decline action to the Session Controller.
    func popupCancelCall() {
        delegate?.callViewDidRequestEnd(self)
    }

    /// Hands the answer action to the Session Controller.
    func popupAcceptCall() {
        requestAccept()
    }
}

extension CallDMViewManager: @MainActor CallingMainViewDelegate {
    /// Switches the current call between full-screen and popup display.
    func switchMainViewDisplayType() {
        switchDisplayMode()
    }

    /// Hands the end action of the current call's full-screen page to the Session Controller.
    func mainViewCancelCall() {
        delegate?.callViewDidRequestEnd(self)
    }

    /// Locks the answer action of the callee's full-screen page and hands it to the Session Controller.
    func mainViewAcceptCall() {
        requestAccept()
    }

    /// The popup and full screen share the answer action: lock the button and show the loading animation first, then notify the Session.
    private func requestAccept() {
        guard isAccepting == false else {
            return
        }
        beginAccepting()
        delegate?.callViewDidRequestAccept(self)
    }

    /// Hands the camera orientation switch to the Session Controller.
    func mainViewSwitchCameraPosition() {
        delegate?.callViewDidSwitchCamera(self)
    }

    /// Hands the microphone toggle to the Session Controller.
    func mainViewEnableMicro(enable: Bool) {
        delegate?.callView(self, setMicrophone: enable)
    }

    /// Hands the camera toggle to the Session Controller.
    func mainViewEnableCamera(enable: Bool) {
        delegate?.callView(self, setCamera: enable)
    }

    /// Hands the built-in audio output switch to the Session Controller.
    func mainViewSoundClicked() {
        delegate?.callViewDidSwitchAudio(self)
    }
}

extension CallDMViewManager: CallingPopupViewDelegate {
    /// Restores the full-screen page after tapping the in-call popup.
    func callingPopupDidTapped() {
        showFullScreen()
    }
}
