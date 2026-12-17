//
//  CallGroupViewManager+Delegate.swift
//  MOSS
//

import UIKit

extension CallGroupViewManager: @MainActor GroupCallWaitingPopupViewDelegate {
    /// Switches the group incoming call popup to the full-screen waiting page.
    func waitingPopupSwitchToMainView() {
        showWaitingFullScreen()
    }

    /// Declining from the popup reuses the unified end entry.
    func waitingPopupRefuseCall() {
        delegate?.callViewDidRequestEnd(self)
    }

    /// The popup and full screen share the answer entry, to avoid duplicate requests.
    func waitingPopupAcceptCall() {
        waitingAcceptCall()
    }
}

extension CallGroupViewManager: @MainActor GroupCallWaitingViewControllerDelegate {
    /// Shrinks the full-screen waiting page back to the group incoming call popup.
    func waitingSwitchToPopupView() {
        showWaitingPopup()
    }

    /// Declining from full screen reuses the unified end entry.
    func waitingRefuseCall() {
        delegate?.callViewDidRequestEnd(self)
    }

    /// Requests the Session to answer; button state is controlled by the Session.
    func waitingAcceptCall() {
        guard !isAccepting else {
            return
        }
        delegate?.callViewDidRequestAccept(self)
    }
}

extension CallGroupViewManager: @MainActor GroupCallingViewControllerDelegate {
    /// Shrinks the call page while keeping the timer.
    func callingSwitchToPopupView() {
        showCallingPopup()
    }

    /// Syncs the timer text of the original page to the shrunk popup.
    func callingDurationTextUpdated(text: String?) {
        callingPopup?.callText = text
    }

    /// Forwards the camera orientation action.
    func callingSwitchCamera() {
        delegate?.callViewDidSwitchCamera(self)
    }

    /// Reuses the group member picker; the pick callback only affects the session at the time the picker was opened.
    func callingAddMember() {
        guard let groupID, let meetingViewController,
              meetingViewController.presentedViewController == nil else {
            return
        }
        let currentPresentationID = presentationID
        let config = PresentGroupCallMemberConfiguration(
            groupId: groupID, callingPubkeys: members.map(\.pubkey), fromVC: meetingViewController
        ) { [weak self] pubkeys in
            guard let self, self.presentationID == currentPresentationID else {
                return
            }
            self.delegate?.callView(self, invite: pubkeys)
        }
        ChatServiceInstance()?.presentGroupCallMember(config: config)
    }

    /// Forwards the microphone toggle.
    func callingEnableMicro(enable: Bool) {
        delegate?.callView(self, setMicrophone: enable)
    }

    /// Forwards the camera toggle.
    func callingEnableCamera(enable: Bool) {
        delegate?.callView(self, setCamera: enable)
    }

    /// Forwards the audio output action.
    func callingSwitchSound() {
        delegate?.callViewDidSwitchAudio(self)
    }

    /// Forwards the group call hang-up.
    func callingEndCall() {
        delegate?.callViewDidRequestEnd(self)
    }
}

extension CallGroupViewManager: GroupCallingPopupViewDelegate {
    /// Restores the group call full-screen page.
    func groupCallingPopupViewDidTapped() {
        showFullScreen()
    }
}
