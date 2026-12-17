//
//  ChannelChatDetailViewController+Action.swift
//  MOSS
//

import MossClientUI
import MossClientNet

import MossClientDB
import MossClientRelay
import UIKit
import MossKit

extension ChannelChatDetailViewController {
    @objc
    func shareButtonAction() {
        if selfMemberEntity?.isHidden == true {
            MSAlert.showToast(title: "channel_invisible_restricted_action_toast".localized)
            return
        }
        presentChannelShareSheet()
    }

    private func presentChannelShareSheet() {
        guard let linkCode = channelEntity?.linkCode,
              let shortURL = ChannelService.composeChannelShareLink(linkCode: linkCode) else {
            return
        }
        let inviterName = AccountServiceInstance()?.userAccount?.metadata?.userName ?? ""
        let channelName = channelEntity?.name ?? ""
        let inviteDesc = String(
            format: "channel_share_link_invite_desc".localized,
            inviterName,
            channelName
        )
        let shareText = "\(shortURL)\n\(inviteDesc)"
        let activityViewController = UIActivityViewController(
            activityItems: [shareText],
            applicationActivities: nil
        )
        if let popover = activityViewController.popoverPresentationController {
            popover.sourceView = shareButton
            popover.sourceRect = shareButton.bounds
        }
        present(activityViewController, animated: true)
    }

    func enterChannelMemberList() {
        let memberListVC = ChannelMemberListViewController(channelId: channelId)
        navigationController?.pushViewController(memberListVC, animated: true)
    }

    func enterChannelAddMemberPage() {
        ChannelService.presentChannelAddMember(channelId: channelId)
    }

    func enterChannelRemoveMemberPage() {
        ChannelService.presentChannelRemoveMember(channelId: channelId)
    }

    func enterChannelInfoEditPage() {
        let role = selfMemberEntity?.role
        let enterFrom: ChannelEditInfoViewController.EnterFrom
        if role == .owner || role == .admin {
            enterFrom = .detailEditor
        } else {
            enterFrom = .detailViewer
        }
        let config = ChannelEditInfoViewController.Configuration(enterFrom: enterFrom, channelId: channelId)
        let editInfoVC = ChannelEditInfoViewController(configuration: config)
        navigationController?.pushViewController(editInfoVC, animated: true)
    }

    func enterChannelManagePage() {
        guard let channelEntity, let selfMemberEntity else {
            return
        }
        let manageVC = ChannelChatManageViewController(
            channelEntity: channelEntity,
            selfMemberEntity: selfMemberEntity
        )
        navigationController?.pushViewController(manageVC, animated: true)
    }

    func enterChannelQRCodePage() {
        QRCodeServiceInstance()?.showQRCode(channelId: channelId)
    }

    func enterChannelNoticePage() {
        guard let channelEntity, let selfMemberEntity else {
            return
        }
        if channelEntity.notice?.isEmpty == false {
            ChannelService.pushChannelNotice(channelId: channelId)
            return
        }
        switch selfMemberEntity.role {
        case .owner, .admin:
            ChannelService.pushChannelNotice(channelId: channelId)
        case .member:
            MSAlert.showSingleAlert(title: "channel_profile_announcement_edit_permission_footer_label".localized)
        }
    }

    func enterChannelRemarkPage() {
        guard let channelEntity else {
            return
        }
        let remarkVC = ChatRemarkViewController(context: .channel(channelEntity))
        navigationController?.pushViewController(remarkVC, animated: true)
    }

    func enterChannelMyAliasPage() {
        let myAliasVC = ChatMyAliasViewController(context: .channel(channelId: channelId))
        navigationController?.pushViewController(myAliasVC, animated: true)
    }

    func enterChannelSearchHistoryPage() {
        SearchServiceInstance()?.pushSearchMessagePage(chatID: channelId)
    }

    func muteAction(isMute: Bool) {
        chatOperator?.mute(id: channelId, isMute: isMute)
    }

    func stickyAction(isSticky: Bool) {
        chatOperator?.sticky(id: channelId, isSticky: isSticky)
    }

    func saveToContactsAction(enable: Bool) {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return
        }
        let sendChatExtAttr = SendChatExtAttr(keyPair: keyPair)
        sendChatExtAttr.sendEvent(recipient: channelId, saveToContacts: enable)
        try? ChannelMetadataOpr.shared.updateExtraInfo(id: channelId, saveToContacts: enable)
    }

    func onScreenNamesAction(enable: Bool) {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return
        }
        let sendChatExtAttr = SendChatExtAttr(keyPair: keyPair)
        sendChatExtAttr.sendEvent(recipient: channelId, onScreenNames: enable)
        try? ChannelMetadataOpr.shared.updateExtraInfo(id: channelId, onScreenNames: enable)
    }

    func showClearHistorySheet() {
        MSSheet.showSheetWithoutTitle(from: self) { [weak self] sheet in
            sheet.addItemView(
                title: "chat_details_clear_history".localized,
                titleColor: .error6
            ) {
                guard let self else { return }
                self.chatOperator?.clearChatHistory(id: self.channelId)
            }
            sheet.addSeparatorView()
            sheet.addCancelItemView()
        }
    }

    func showReportSheet() {
        var config = MSSheetConfiguration.default()
        config.messageText = "channel_profile_report_spam_sheet_desc".localized
        config.redButtonText = "chat_details_report_spam_popup_menu_report".localized
        config.redButtonAction = { [weak self] in
            self?.reportChannel()
        }
        MSSheet.showSheet(config: config)
    }

    func showLeaveChannelSheet() {
        var config = MSSheetConfiguration.default()
        let channelName = channelEntity?.name ?? channelId
        config.messageText = String(format: "channel_profile_leave_channel_desc".localized, channelName)
        config.redButtonText = "channel_profile_leave_channel_label".localized
        config.redButtonAction = { [weak self] in
            var clearHistory = false
            if let extraView = config.extraView as? ChatDetailClearGroupHistoryView {
                clearHistory = extraView.isSelected
            }
            self?.leaveChannel(clearHistory: clearHistory)
        }
        let extraView = ChatDetailClearGroupHistoryView(scene: .channel)
        extraView.isSelected = true
        config.extraView = extraView
        MSSheet.showSheet(config: config)
    }

    func showDeleteChannelSheet() {
        var config = MSSheetConfiguration.default()
        config.messageText = "group_detail_delete_chat_popup_desc".localized
        config.redButtonText = "channel_profile_delete_channel_btn".localized
        config.redButtonAction = { [weak self] in
            guard let self else { return }
            chatOperator?.delete(id: channelId, chatType: .channel)
            navigationController?.popToRootViewController(animated: true)
        }
        MSSheet.showSheet(config: config)
    }

    // MARK: - Private

    private func reportChannel() {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return
        }
        beginLoading()

        Task { @MainActor in
            do {
                let apiService = MossApiService(keyPair: keyPair)
                try await apiService.submitSpamChannel(channelId: self.channelId)
                self.endLoading()
                ChatILog("Report channel success")
                MSAlert.showDoneToast()
            } catch {
                self.endLoading()
                ChatELog("Report channel error: \(error)")
                error.showApiErrorToast()
            }
        }
    }

    private func leaveChannel(clearHistory: Bool = false) {
        beginLoading()

        Task { @MainActor in
            do {
                try await channelService?.leaveChannel(id: self.channelId)
                if clearHistory {
                    self.chatOperator?.delete(id: self.channelId, chatType: .channel)
                }
                self.endLoading()
                self.navigationController?.popToRootViewController(animated: true)
            } catch {
                ChatELog("leave channel error: \(error)")
                self.endLoading()
                error.showApiErrorToast()
            }
        }
    }
}
