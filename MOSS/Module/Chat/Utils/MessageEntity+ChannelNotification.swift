//
//  MessageEntity+ChannelNotification.swift
//  MOSS
//

import MossClientDB
import Foundation
import MossKit

extension MessageEntity {

    /// Builds the gray notification text from the channel notification type and the current user's role.
    func formatChannelNotificationText(
        _ notificationMessage: NotificationMessage,
        channelId: String
    ) -> ActionTextBuilder.TextWithRange {
        var text = ""
        var actionRange: NSRange?

        switch notificationMessage {
        case .channelCreated(let info):
            text = String(
                format: "channel_chat_noti_channel_created".localized,
                info.username,
                info.channelName
            )
        case .channelInviteesJoined(let info):
            text = formatChannelInviteesJoinedText(info: info)
        case .channelPreviewJoined(let info):
            text = formatChannelPreviewJoinedText(info: info)
        case .channelPreviewJoinedAnon:
            text = "channel_chat_noti_preview_join_someone_joined".localized
        case .channelPreviewJoinedAnonymouslySelf:
            text = "channel_chat_noti_preview_join_you_joined_anonymously".localized
        case .channelMemberRemoved(let info):
            text = formatChannelMemberRemovedText(info: info)
        case .channelMemberRemovedSelf:
            text = "channel_chat_noti_member_removed_removed_user".localized
        case .channelNameChanged(let info):
            text = String(
                format: "channel_chat_noti_info_channel_name_changed".localized,
                info.username,
                info.channelName
            )
        case .channelDescChanged(let info):
            text = "channel_chat_noti_info_channel_desc_changed_prefix".localizedFormat(info.username)
            actionRange = appendViewDetailsActionText(to: &text)
        case .channelMemberLeft:
            text = "channel_chat_noti_you_left_channel".localized
        case .channelAdminAdded(let info):
            let result = formatChannelAdminAddedText(info: info, channelId: channelId)
            text = result.text
            actionRange = result.actionRange
        case .channelAdminRemoved(let info):
            text = formatChannelAdminRemovedText(info: info, channelId: channelId)
        case .channelOwnerTransferred(let info):
            text = formatChannelOwnerTransferredText(info: info)
        case .channelMuteAllEnabled(let info):
            text = formatChannelMuteAllEnabledText(info: info)
        case .channelMuteAllDisabled(let info):
            text = formatChannelMuteAllDisabledText(info: info)
        case .channelDissolved(let info):
            text = "channel_profile_manage_dissolve_noti_channel_dissolved".localizedFormat(info.username)
        default:
            text = ""
        }

        return .init(text: text, actionRange: actionRange)
    }

    private func formatChannelInviteesJoinedText(
        info: NotificationMessage.ChannelInviteesJoinedInfo
    ) -> String {
        if info.pubkeys.contains(currentPubkey) {
            return "channel_chat_noti_invited_you_to_channel".localizedFormat(info.operatorUsername)
        }

        var text: String
        if info.number > 1 {
            text = String(
                format: "channel_chat_noti_member_instantly_joined_multiple".localized,
                info.username,
                String(info.number - 1)
            )
        } else {
            text = "channel_chat_noti_member_instantly_joined_single".localizedFormat(info.username)
        }

        if info.operatorPubkey == currentPubkey && info.hasPending {
            text += "\n" + "channel_chat_noti_other_invitees_need_self_consent".localized
        }
        return text
    }

    private func formatChannelPreviewJoinedText(
        info: NotificationMessage.ChannelPreviewJoinedInfo
    ) -> String {
        if info.pubkey == currentPubkey {
            return "channel_chat_noti_preview_join_you_joined".localized
        }
        return "channel_chat_noti_preview_join_member_joined".localizedFormat(info.username)
    }

    private func formatChannelMemberRemovedText(
        info: NotificationMessage.ChannelMemberRemovedInfo
    ) -> String {
        guard !info.allAnonymous, let username = info.username else {
            if info.number > 1 {
                return "channel_chat_noti_member_removed_others_multi_invisible".localizedFormat(String(info.number))
            }
            return "channel_chat_noti_member_removed_others_single_invisible".localized
        }

        if info.number > 1 {
            return String(
                format: "channel_chat_noti_member_removed_others_multi_visible".localized,
                username,
                String(info.number - 1)
            )
        }
        return "channel_chat_noti_member_removed_others_single_visible".localizedFormat(username)
    }

    private func formatChannelAdminAddedText(
        info: NotificationMessage.ChannelAdminAddedInfo,
        channelId: String
    ) -> ActionTextBuilder.TextWithRange {
        var text: String
        var actionRange: NSRange?

        if info.ownerPubkey == currentPubkey {
            text = "channel_chat_noti_admin_added_multiple_by_owner".localizedFormat(info.adminNameString)
        } else if info.admins.contains(where: { $0.pubkey == currentPubkey }) {
            let ownerName = channelOwnerName(channelId: channelId, ownerPubkey: info.ownerPubkey)
            text = "channel_chat_noti_admin_assigned_by_owner".localizedFormat(ownerName)
            actionRange = appendViewDetailsActionText(to: &text)
        } else {
            text = "channel_chat_noti_admin_added_others".localizedFormat(info.adminNameString)
        }
        return .init(text: text, actionRange: actionRange)
    }

    private func formatChannelAdminRemovedText(
        info: NotificationMessage.ChannelAdminRemovedInfo,
        channelId: String
    ) -> String {
        if info.ownerPubkey == currentPubkey {
            return "channel_chat_noti_admin_removed_by_owner_executor".localizedFormat(info.username)
        }
        if info.removedAdminPubkey == currentPubkey {
            let ownerName = channelOwnerName(channelId: channelId, ownerPubkey: info.ownerPubkey)
            return "channel_chat_noti_admin_removed_by_owner_former_admin".localizedFormat(ownerName)
        }
        return "channel_chat_noti_admin_removed_by_owner_viewer".localizedFormat(info.username)
    }

    private func formatChannelOwnerTransferredText(
        info: NotificationMessage.ChannelOwnerTransferredInfo
    ) -> String {
        if info.pubkey == currentPubkey {
            return "channel_chat_noti_transfer_new_owner_recipient".localized
        }
        return "channel_chat_noti_transfer_new_owner_initiator".localizedFormat(info.username)
    }

    private func formatChannelMuteAllEnabledText(
        info: NotificationMessage.ChannelMuteAllEnabledInfo
    ) -> String {
        if info.pubkey == currentPubkey {
            return "channel_chat_mute_all_members_enabled_noti_operator".localized
        }
        return "channel_chat_mute_all_members_enabled_noti_others".localizedFormat(info.username)
    }

    private func formatChannelMuteAllDisabledText(
        info: NotificationMessage.ChannelMuteAllDisabledInfo
    ) -> String {
        if info.pubkey == currentPubkey {
            return "channel_chat_mute_all_members_disabled_noti_operator".localized
        }
        return "channel_chat_mute_all_members_disabled_noti_others".localizedFormat(info.username)
    }

    private func channelOwnerName(channelId: String, ownerPubkey: String) -> String {
        return ChannelMemberOpr.shared.findChannelUserNameForMessage(
            channelId: channelId,
            pubkey: ownerPubkey
        )
    }

    /// Appends a tappable "View Details" text to the end of the gray text.
    private func appendViewDetailsActionText(to text: inout String) -> NSRange {
        let actionText = "group_manage_admin_view_details_btn".localized
        text += " \(actionText)"
        return (text as NSString).range(of: actionText)
    }
}
