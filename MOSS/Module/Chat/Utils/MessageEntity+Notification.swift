//
//  MessageEntity+LastNotification.swift
//  MOSS
//

import MossClientDB
import MossKit

extension MessageEntity {

    func formatNotificationText(chatId: String) -> ActionTextBuilder.TextWithRange {
        guard self.type == .notification else {
            return .init(text: "", actionRange: nil)
        }

        let notificationMessage: NotificationMessage
        do {
            notificationMessage = try self.plaintext.parse(to: NotificationMessage.self)
        } catch {
            ChatELog("MessageEntity formatNotificationText Failed to parse notification message: \(error)")
            return .init(text: "", actionRange: nil)
        }

        var text = ""

        switch notificationMessage {
        case .plaintext(let info):
            // Use the original text directly; no localization conversion here.
            text = info.text
        case .create(let info):
            text = formatCreateText(info: info)
        case .rename(let info):
            text = formatRenameText(info: info)
        case .add(let info):
            let selfEntity = GroupMemberOpr.shared.findSelf(groupId: chatId)
            let selfIsOwner = selfEntity?.role == .owner
            text = formatAddText(info: info, selfIsOwner: selfIsOwner)
        case .remove(let info):
            let selfEntity = GroupMemberOpr.shared.findSelf(groupId: chatId)
            let selfIsOwner = selfEntity?.role == .owner
            text = formatRemoveText(info: info, selfIsOwner: selfIsOwner)
        case .leave:
            text = "message_inform_group_self_left".localized
        case .disbanded(let info):
            text = "\(info.founder) " + "message_inform_group_disband".localized
        case .join(let info):
            text = formatJoinText(info: info)
        case .addAdmin(let info):
            let selfEntity = GroupMemberOpr.shared.findSelf(groupId: chatId)
            let selfIsOwner = selfEntity?.role == .owner
            return formatAddAdminText(info: info, selfIsOwner: selfIsOwner)
        case .removeAdmin(let info):
            let selfEntity = GroupMemberOpr.shared.findSelf(groupId: chatId)
            let selfIsOwner = selfEntity?.role == .owner
            return formatRemoveAdminText(info: info, selfIsOwner: selfIsOwner)
        case .changeOwner(let info):
            text = formatChangeOwnerText(info: info)
        case .channelCreated,
             .channelInviteesJoined,
             .channelPreviewJoined,
             .channelPreviewJoinedAnon,
             .channelPreviewJoinedAnonymouslySelf,
             .channelMemberRemoved,
             .channelMemberRemovedSelf,
             .channelNameChanged,
             .channelDescChanged,
             .channelMemberLeft,
             .channelAdminAdded,
             .channelAdminRemoved,
             .channelOwnerTransferred,
             .channelMuteAllEnabled,
             .channelMuteAllDisabled,
             .channelDissolved:
            return formatChannelNotificationText(
                notificationMessage,
                channelId: chatId
            )
        }

        return .init(text: text, actionRange: nil)
    }

    // MARK: notification

    private func formatCreateText(info: NotificationMessage.CreateInfo) -> String {
        var text = "\(info.founder) "
        text += "message_inform_group_created".localized + " "
        text += "\"\(info.groupName)\""
        return text
    }

    private func formatRenameText(info: NotificationMessage.RenameInfo) -> String {
        var text = "\(info.founder) "
        text += "message_inform_group_name_change".localized + " "
        text += "\"\(info.groupName)\""
        return text
    }

    private func formatAddText(
        info: NotificationMessage.AddInfo,
        selfIsOwner: Bool
    ) -> String {
        var text = ""
        if info.pubkeys.contains(currentPubkey) && !selfIsOwner {
            text += "\(info.founder) "
            text += "message_inform_group_self_invited".localized
        } else {
            text += "\(info.username) "
            if info.number > 0 {
                text += String(format: "message_inform_group_add_multi".localized, String(info.number))
            } else {
                text += "message_inform_group_add_single".localized + " "
            }
        }
        return text
    }

    private func formatRemoveText(
        info: NotificationMessage.RemoveInfo,
        selfIsOwner: Bool
    ) -> String {
        var text = ""
        if info.pubkeys.contains(currentPubkey) && !selfIsOwner {
            text += "\(info.founder) "
            text += "message_inform_group_self_removed".localized
        } else {
            text += "\(info.username) "
            if info.number > 0 {
                text += String(format: "message_inform_group_remove_multi".localized, String(info.number))
            } else {
                text += "message_inform_group_remove_single".localized + " "
            }
        }
        return text
    }

    private func formatJoinText(info: NotificationMessage.JoinInfo) -> String {
        var text = ""
        if info.pubkey == currentPubkey {
            text = "message_inform_group_joined_by_sharing_self".localized
        } else {
            text = "\(info.username) \("message_inform_group_joined_by_sharing".localized)"
        }
        return text
    }

    private func formatAddAdminText(
        info: NotificationMessage.AddAdminInfo,
        selfIsOwner: Bool
    ) -> ActionTextBuilder.TextWithRange {
        var text = ""
        var actionRange: NSRange?
        // Based on the current user's role, three cases: group owner, newly added admin, other members
        if selfIsOwner {
            text = "group_manage_admin_added_multiple_by_owner_msg".localizedFormat(info.adminNameString)
        } else {
            // I was added as an admin
            if info.adminPubkeys.contains(currentPubkey) {
                text = "group_manage_admin_assigned_by_owner_msg".localizedFormat(info.ownerName)
                let actionText = "group_manage_admin_view_details_btn".localized
                text += " \(actionText)"
                actionRange = (text as NSString).range(of: actionText)
            } else {
                // Other group members
                text = "group_manage_admin_added_others_msg".localizedFormat(info.adminNameString)
            }
        }
        return .init(text: text, actionRange: actionRange)
    }

    private func formatChangeOwnerText(
        info: NotificationMessage.ChangeOwnerInfo
    ) -> String {
        if currentPubkey == info.newOwnerPubkey {
            // The current user is the new group owner
            return "group_manage_transfer_you_are_new_owner".localized
        } else {
            // The current user is not the new group owner
            return "group_manage_transfer_user_is_new_owner".localizedFormat(info.newOwnerName)
        }
    }

    private func formatRemoveAdminText(
        info: NotificationMessage.RemoveAdminInfo,
        selfIsOwner: Bool
    ) -> ActionTextBuilder.TextWithRange {
        var text = ""
        // Based on the current user's role, three cases: group owner, removed admin, other members
        if selfIsOwner {
            text = "group_manage_admin_removed_by_owner_executor_msg".localizedFormat(info.adminNameString)
        } else {
            // I was removed as an admin
            if info.adminPubkeys.contains(currentPubkey) {
                text = "group_manage_admin_removed_by_owner_former_admin_msg".localizedFormat(info.ownerName)
            } else {
                // Other group members
                text = "group_manage_admin_removed_by_owner_viewer_msg".localizedFormat(info.adminNameString)
            }
        }
        return .init(text: text, actionRange: nil)
    }
}
