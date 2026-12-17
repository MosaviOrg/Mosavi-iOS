//
//  GroupChatDetailViewController+Action.swift
//  MOSS
//

import MossClientUI
import MossClientNet

import MossClientDB
import MossClientRelay
import MossKit

extension GroupChatDetailViewController {
    func enterGroupMemberList() {
        let listVC = GroupChatMemberListViewController(groupId: groupId)
        navigationController?.pushViewController(listVC, animated: true)
    }

    func enterGroupInfoEditPage() {
        let role = selfMemberEntity?.role
        let enterFrom: GroupChatEditInfoViewController.EnterFrom = role == .owner || role == .admin
            ? .detailEditor
            : .detailViewer
        let config = GroupChatEditInfoViewController.Configuration(
            enterFrom: enterFrom,
            groupId: groupId
        )
        let editInfoVC = GroupChatEditInfoViewController(configuration: config)
        navigationController?.pushViewController(editInfoVC, animated: true)
    }

    func presentAddMemberPage() {
        let addMemberVC = GroupChatAddMemberViewController(groupId: groupId)
        let groupNav = ChatBaseNavigationController(rootViewController: addMemberVC)
        navigationController?.present(groupNav, animated: true)
    }

    func presentRemoveMemberPage() {
        let removeMemberVC = GroupRemoveMemberViewController(groupId: groupId)
        let groupNav = ChatBaseNavigationController(rootViewController: removeMemberVC)
        navigationController?.present(groupNav, animated: true)
    }

    func presentShareGroupPage() {
        let config = PresentContactListConfiguration(
            enterFrom: .groupShare,
            chatId: groupId,
            confirmBlock: { [weak self] pubkey, extraText in
                guard let self else { return }
                guard let keyPair = AccountServiceInstance()?.keyPair else {
                    return
                }
                let msgSender = ChatMsgSender(chatId: pubkey, chatType: .dm, keyPair: keyPair)
                _ = try? msgSender.sendGroupCard(groupId: groupId)
                if let extraText, extraText.count > 0 {
                    _ = try? msgSender.sendText(plaintext: extraText)
                }
            }
        )
        ContactServiceInstance()?.presentContactList(config: config)
    }

    func enterGroupQRcodePage() {
        QRCodeServiceInstance()?.showQRCode(groupId: groupId)
    }

    func enterGroupNoticePage() {
        guard let groupEntity, let selfMemberEntity else {
            return
        }
        if groupEntity.notice?.isEmpty == false {
            GroupService.pushGroupNotice(groupId: groupId)
            return
        }
        switch selfMemberEntity.role {
        case .owner, .admin:
            GroupService.pushGroupNotice(groupId: groupId)
        case .member:
            MSAlert.showSingleAlert(title: "group_notice_reject_edit".localized)
        }
    }

    func enterGroupRemarkPage() {
        guard let groupEntity else {
            return
        }
        let remarkVC = ChatRemarkViewController(context: .group(groupEntity))
        navigationController?.pushViewController(remarkVC, animated: true)
    }

    func enterGroupManagePage() {
        guard let groupEntity, let selfMemberEntity else {
            return
        }
        let manageVC = GroupChatManageViewController(groupEntity: groupEntity,
                                                     selfMemberEntity: selfMemberEntity)
        navigationController?.pushViewController(manageVC, animated: true)
    }

    func enterGroupMyAliasPage() {
        let myAliasVC = ChatMyAliasViewController(context: .group(groupId: groupId))
        navigationController?.pushViewController(myAliasVC, animated: true)
    }

    func muteAction(isMute: Bool) {
        guard let chatEntity else {
            return
        }
        chatOperator?.mute(id: chatEntity.id, isMute: isMute)
    }

    func stickyAction(isSticky: Bool) {
        guard let chatEntity else {
            return
        }
        chatOperator?.sticky(id: chatEntity.id, isSticky: isSticky)
    }

    func saveToContactsAction(enable: Bool) {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return
        }
        // send event to update saveToContacts
        let sendChatExtAttr = SendChatExtAttr(keyPair: keyPair)
        sendChatExtAttr.sendEvent(recipient: groupId, saveToContacts: enable)
        try? GroupMetadataOpr.shared.updateExtraInfo(id: groupId, saveToContacts: enable)
    }

    func onScreenNamesAction(enable: Bool) {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return
        }
        // send event to update onScreenNames
        let sendChatExtAttr = SendChatExtAttr(keyPair: keyPair)
        sendChatExtAttr.sendEvent(recipient: groupId, onScreenNames: enable)
        try? GroupMetadataOpr.shared.updateExtraInfo(id: groupId, onScreenNames: enable)
    }

    func enterGroupSearchHistoryPage() {
        SearchServiceInstance()?.pushSearchMessagePage(chatID: groupId)
    }

    func showClearHistorySheet() {
        MSSheet.showSheetWithoutTitle(from: self) { sheet in
            sheet.addItemView(
                title: "chat_details_clear_history".localized,
                titleColor: .error6
            ) { [weak self] in
                guard let self else { return }
                chatOperator?.clearChatHistory(id: groupId)
            }
            sheet.addSeparatorView()
            sheet.addCancelItemView()
        }
    }

    func showLeaveGroupSheet() {
        // show leave alert
        var config: MSSheetConfiguration = .default()
        let groupText = "\"\(groupEntity?.name ?? "")\""
        config.messageText = "group_detail_leave_popup_desc".localized + groupText
        config.redButtonText = "group_detail_leave".localized
        config.redButtonAction = { [weak self] in
            var clearHistory = false
            if let extraView = config.extraView as? ChatDetailClearGroupHistoryView {
                clearHistory = extraView.isSelected
            }
            self?.leaveGroup(clearHistory: clearHistory)
        }
        let extraView = ChatDetailClearGroupHistoryView()
        extraView.isSelected = true
        config.extraView = extraView
        MSSheet.showSheet(config: config)
    }

    func showDeleteGroupSheet() {
        var config = MSSheetConfiguration.default()
        config.messageText = "group_detail_delete_chat_popup_desc".localized
        config.redButtonText = "group_detail_delete_chat".localized
        config.redButtonAction = { [weak self] in
            guard let self else { return }
            // Clear history and delete chat
            chatOperator?.delete(id: groupId, chatType: .group)
            navigationController?.popToRootViewController(animated: true)
        }
        MSSheet.showSheet(config: config)
    }

    func showReportSheet() {
        var config = MSSheetConfiguration.default()
        config.messageText = "group_details_report_spam_popup_desc".localized
        config.redButtonText = "chat_details_report_spam_popup_menu_report".localized
        config.redButtonAction = { [weak self] in
            self?.reportChat()
        }
        MSSheet.showSheet(config: config)
    }

    func presentBurnAfterReadTTL() {
        // Only admin can toggle burn after read
        let role = selfMemberEntity?.role
        guard role == .owner || role == .admin else {
            MSAlert.showSingleAlert(title: "chat_disappear_msg_group_toggle_no_permission_popup_content".localized)
            tableView.reloadData()
            return
        }
        guard let chatEntity else {
            return
        }
        let burnAfterReadVC = ChatBurnAfterReadSettingsViewController(chatEntity: chatEntity)
        burnAfterReadVC.modalPresentationStyle = .fullScreen
        present(burnAfterReadVC, animated: true) { [weak self] in
            self?.tableView.reloadData()
        }
    }

    func closeBurnAfterRead() {
        // Only owner/admin can close burn after read
        let role = selfMemberEntity?.role
        guard role == .owner || role == .admin else {
            MSAlert.showSingleAlert(title: "chat_disappear_msg_group_toggle_no_permission_popup_content".localized)
            tableView.reloadData()
            return
        }
        let loadingView = MSAlert.loadingToast(from: self)
        loadingView.presentAlert()

        Task { @MainActor in
            do {
                try await BARService?.closeBurnAfterRead(id: groupId, chatType: .group)
                loadingView.dismissAlert()
                // Set successfully; refresh the UI via notification
//                reloadData()
            } catch {
                ChatELog("GroupChatDetailViewController Close burn after read error: \(error)")
                loadingView.dismissAlert()
                tableView.reloadData()
                error.showApiErrorToast()
            }
        }
    }

    // MARK: - Private

    private func reportChat() {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return
        }
        Task { @MainActor in
            do {
                let apiService = MossApiService(keyPair: keyPair)
                try await apiService.submitSpamGroup(groupId: groupId)
                ChatILog("Report group success")
                MSAlert.showDoneToast()
            } catch {
                ChatELog("Report group error: \(error)")
                error.showApiErrorToast()
            }
        }
    }

    private func leaveGroup(clearHistory: Bool = false) {
        let loadingView = MSAlert.loadingToast(from: self)
        loadingView.presentAlert()

        Task { @MainActor in
            do {
                try await groupService?.leaveGroupV2(id: self.groupId)
                if clearHistory {
                    chatOperator?.delete(id: self.groupId, chatType: .group)
                }
                loadingView.dismissAlert()
                self.navigationController?.popToRootViewController(animated: true)
            } catch {
                ChatELog("leave group error: \(error)")
                loadingView.dismissAlert()
                error.showApiErrorToast()
            }
        }
    }
}
