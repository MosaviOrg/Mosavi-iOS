//
//  CallGroupViewManager+Presentation.swift
//  MOSS
//

import SnapKit
import UIKit
import MossKit
import MossClientDB

// MARK: - Page Presentation

extension CallGroupViewManager {
    /// Shows the group incoming call popup only once, keeping the existing full-screen waiting page.
    func showWaitingPopup() {
        guard let groupID, let inviter else {
            return
        }
        let window = windowCoordinator.ensureWindow()
        if waitingPopup == nil {
            let popup = GroupCallWaitingPopupView(groupID: groupID, callerPubkey: inviter)
            popup.delegate = self
            window.addSubview(popup)
            popup.snp.makeConstraints { make in
                make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top + ChatCallBaseUI.Popup.topPadding)
                make.left.right.equalToSuperview().inset(ChatCallBaseUI.Popup.lrPadding)
                make.height.equalTo(ChatCallBaseUI.Group.waitingPopupHeight)
            }
            waitingPopup = popup
        }
        waitingViewController?.view.isHidden = true
        waitingPopup?.isHidden = false
        waitingPopup?.updateMembers(members: members)
        window.currentView = waitingPopup
        if isAccepting {
            beginAccepting()
        }
    }

    /// Shows the group invitation full-screen page; the same Session still handles answer/decline.
    func showWaitingFullScreen() {
        guard let groupID, let inviter else {
            return
        }
        let window = windowCoordinator.ensureWindow()
        if waitingViewController == nil {
            let controller = GroupCallWaitingViewController(groupID: groupID, callerPubkey: inviter)
            controller.delegate = self
            waitingViewController = controller
            window.rootViewController = controller
            controller.loadViewIfNeeded()
        }
        waitingPopup?.isHidden = true
        waitingViewController?.view.isHidden = false
        waitingViewController?.updateMembers(members: members)
        window.currentView = waitingViewController?.view
        if isAccepting {
            beginAccepting()
        }
    }

    /// Shows the create or join waiting page; later member and media refreshes reuse the same page.
    func showMeeting(groupID: String, localPubkey: String, inviter: String, members: [CallActiveMember]) {
        updateMemberSnapshot(members)
        if meetingViewController != nil, self.groupID == groupID, self.localPubkey == localPubkey {
            isAccepting = false
            return
        }
        self.groupID = groupID
        self.localPubkey = localPubkey
        self.inviter = inviter
        waitingPopup?.removeFromSuperview()
        waitingPopup = nil
        waitingViewController = nil
        isAccepting = false
        let controller = GroupCallingViewController(
            groupID: groupID,
            callerPubkey: inviter,
            localPubkey: localPubkey
        )
        controller.delegate = self
        meetingViewController = controller
        let window = windowCoordinator.ensureWindow()
        window.rootViewController = controller
        controller.loadViewIfNeeded()
        // The page can be created before the Stream join; the invite entry opens only after this device has joined.
        updateInviteAvailability()
        showFullScreen()
    }

    /// Shows the original full-screen instance and restores video track binding.
    func showFullScreen() {
        guard let meetingViewController, let window = windowCoordinator.window else {
            return
        }
        isShowingPopup = false
        callingPopup?.isHidden = true
        meetingViewController.view.isHidden = false
        window.currentView = meetingViewController.view
        renderMembers()
    }

    /// Shrinks the joined page, keeping the timer but releasing video binding of the invisible page.
    func showCallingPopup() {
        guard let window = windowCoordinator.window, let meetingViewController else {
            return
        }
        if callingPopup == nil {
            let popup = GroupCallingPopupView()
            popup.delegate = self
            window.addSubview(popup)
            popup.frame.origin = CGPoint(x: SCREEN_WIDTH - popup.frame.width - ChatCallBaseUI.Calling.lrPadding,
                                         y: SAFE_AREA_INSETS.top)
            callingPopup = popup
        }
        isShowingPopup = true
        callingPopup?.callText = hasStartedDuration ? meetingViewController.navigationBar.titleLabel.text : nil
        callingPopup?.enableVideo = meetingViewController.controlView.cameraEnable
        callingPopup?.enableVoice = meetingViewController.controlView.microEnable
        callingPopup?.isHidden = false
        meetingViewController.view.isHidden = true
        window.currentView = callingPopup
        renderMembers()
    }

    // MARK: - View Helpers

    /// Before this device joins, shows a waiting entry; after joining, uses the Session list.
    func updateLocalJoiningPlaceholder(context: CallSessionContext) {
        guard context.chatType == .group, context.role == .callee,
              context.localPhase == .joining else {
            joiningLocalMember = nil
            return
        }
        if joiningLocalMember?.pubkey != context.localPubkey {
            joiningLocalMember = makeMember(pubkey: context.localPubkey, status: .waiting)
        }
    }

    /// Looks up name and avatar; audio/video data is provided by the Session.
    func makeMember(pubkey: String, status: GroupCallingMainMemberModel.Status) -> GroupCallingMainMemberModel {
        let metadata = UserMetadataOpr.shared.find(pubkey: pubkey)
        var model = GroupCallingMainMemberModel(pubkey: pubkey, status: status)
        model.name = metadata?.aliasUserName
        model.avatar = metadata?.pictureURL
        return model
    }

    /// Syncs the current member model to the waiting popup, waiting full screen and call page.
    func refreshMemberViews() {
        waitingPopup?.updateMembers(members: members)
        waitingViewController?.updateMembers(members: members)
        renderMembers()
    }

    /// Refreshes the group call's member list and main picture.
    private func renderMembers() {
        guard let mainView = meetingViewController?.mainView else {
            return
        }

        // Before joining, when the list does not yet contain self, add a waiting item.
        var displayMembers = members
        if let joiningLocalMember, !displayMembers.contains(where: { $0.pubkey == joiningLocalMember.pubkey }) {
            displayMembers.append(joiningLocalMember)
        }

        // When the current member is not in the list, show the first member. When the list is empty, clear the main picture.
        if !displayMembers.contains(where: { $0.pubkey == mainView.mainPubkey }) {
            mainView.updateMainView(pubkey: displayMembers.first?.pubkey)
        }

        // After shrinking to a popup, the hidden full-screen page no longer shows video.
        if isShowingPopup {
            for index in displayMembers.indices {
                displayMembers[index].videoSource = nil
            }
        }
        mainView.updateMembers(members: displayMembers)
    }
}
