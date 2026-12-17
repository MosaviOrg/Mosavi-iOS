//
//  ChatMessageChannelViewController+Action.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit

extension ChatMessageChannelViewController {

    func showMentionUserList() {
        ChatILog("Present mention user list for channel: \(channelId)")
        let config = ChannelMentionListViewController.Configuration(channelId: channelId) { [weak self] mentionAll, list in
            guard let self else { return }
            ChatILog("Present mention completion: \(mentionAll), \(list)")
            didFinishedMention(mentionAll: mentionAll, memberList: list)
        }
        ChannelService.presentChannelMention(config: config)
    }

    func didFinishedMention(
        mentionAll: Bool,
        memberList: [ChannelMentionListViewController.Member]
    ) {
        if mentionAll {
            chatBar.addMentionAll()
        } else if memberList.count > 0 {
            let pubkeyList = memberList.compactMap { $0.pubkey }
            let nameList = memberList.compactMap { $0.name }
            chatBar.addMentionMembers(pubkeyList: pubkeyList, nameList: nameList)
        } else {
            chatBar.addMentionMark()
        }
    }

    // MARK: - Reveal

    /// Before a hidden user performs an action that may reveal their identity, confirm and unhide first.
    /// - Returns: Whether the current action needs to be deferred.
    func performAfterIdentityRevealIfNeeded(_ action: (() -> Void)?) -> Bool {
        guard selfMemberEntity?.isHidden == true else {
            action?()
            return false
        }
        guard !isRevealingIdentity else {
            return true
        }

        MSAlert.showAlert(
            title: "channel_invisible_send_message_will_exit_mode_popup_content".localized,
            leftActionTitle: "universal_cancel_button".localized,
            rightActionTitle: "universal_ok_button".localized,
            leftHandler: {
                MSAlert.dismissAlert()
            },
            rightHandler: { [weak self] in
                MSAlert.dismissAlert()
                guard let self else { return }
                revealIdentity(then: action)
            }
        )
        return true
    }

    private func revealIdentity(then action: (() -> Void)?) {
        guard !isRevealingIdentity else {
            return
        }
        guard let channelService else {
            MSAlert.showNetworkErrorToast()
            return
        }

        isRevealingIdentity = true
        beginLoading()
        Task { @MainActor [weak self] in
            guard let self else {
                return
            }
            do {
                try await channelService.revealIdentity(channelId: self.channelId)
                self.endLoading()
                self.isRevealingIdentity = false
                action?()
            } catch {
                self.endLoading()
                self.isRevealingIdentity = false
                error.showApiErrorToast()
            }
        }
    }

    // MARK: - Block

    /// Shows the confirmation alert for blocking a channel member.
    func showBlockConfirmation(pubkey: String) {
        MSAlert.showAlert(
            title: "channel_profile_manage_ban_menu".localized,
            message: "channel_ban_confirm_popup_content".localized,
            messageTextAlignment: .left,
            rightActionTitle: "universal_ok_button".localized,
            rightActionColor: .error6,
            rightHandler: { [weak self] in
                MSAlert.dismissAlert()
                self?.blockChannelMember(pubkey: pubkey)
            }
        )
    }

    func shouldShowBlockMessage(_ model: MessageModel) -> Bool {
        guard let selfRole = selfMemberEntity?.role else {
            return false
        }
        let targetRole = ChannelMemberOpr.shared.find(channelId: channelId, pubkey: model.userID)?.role ?? .member
        return canBlockMember(selfRole: selfRole, targetRole: targetRole, isSelf: model.ownerType == .`self`)
    }

    private func canBlockMember(
        selfRole: ChannelMemberRole,
        targetRole: ChannelMemberRole,
        isSelf: Bool
    ) -> Bool {
        guard !isSelf else {
            return false
        }
        switch selfRole {
        case .owner:
            return targetRole != .owner
        case .admin:
            return targetRole == .member
        case .member:
            return false
        }
    }

    /// Calls the channel blocklist API and shows a message based on the failure reason of each member.
    private func blockChannelMember(pubkey: String) {
        guard let channelService else {
            MSAlert.showNetworkErrorToast()
            return
        }

        beginLoading()
        Task { @MainActor [weak self] in
            guard let self else { return }
            do {
                let response = try await channelService.addBlacklist(
                    channelId: channelId,
                    pubkeys: [pubkey]
                )
                endLoading()
                showBlockFailureToastIfNeeded(response, pubkey: pubkey)
            } catch {
                endLoading()
                error.showApiErrorToast(from: self)
            }
        }
    }

    private func showBlockFailureToastIfNeeded(_ response: ChannelAddBlacklistResponseData, pubkey: String) {
        if response.succeeded.contains(pubkey) {
            return
        }
        guard let reason = response.failed.first(where: { $0.pubkey == pubkey })?.reason else {
            MSAlert.showErrorToast(title: "universal_operation_error_retry".localized)
            return
        }

        showBlockFailureToast(reason: reason)
    }

    private func showBlockFailureToast(reason: String) {
        switch reason {
        case "already_blocked":
            MSAlert.showToast(title: "channel_chat_ban_user_already_banned_toast".localized)
        case "insufficient_permission":
            MSAlert.showToast(title: "channel_manage_no_longer_admin_action_blocked".localized)
        default:
            MSAlert.showErrorToast(title: "universal_operation_error_retry".localized)
        }
    }
}
