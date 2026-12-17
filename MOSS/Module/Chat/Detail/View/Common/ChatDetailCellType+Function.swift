//
//  ChatDetailCellType+Function.swift
//  MOSS
//

import UIKit

extension ChatDetailCellType {
    var functionTitle: String? {
        switch self {
        case .searchHistoty:
            return "chat_details_history".localized
        case .clearHistory:
            return "chat_details_clear_history".localized
        case .report:
            return "chat_details_report_spam_menu".localized
        case .groupInfo:
            return "group_detail_group_info".localized
        case .channelInfo:
            return "channel_profile_info_entry_label".localized
        case .channelMember:
            return "channel_profile_member_avatars_label".localized
        case .channelQRCode:
            return "channel_profile_qr_code_entry_label".localized
        case .channelNotice:
            return "channel_profile_announcement_entry_label".localized
        case .groupQRCode:
            return "group_detail_QR_code".localized
        case .groupManage:
            return "group_detail_manage_group".localized
        case .channelManage:
            return "channel_profile_manage_page_title".localized
        case .groupRemark:
            return "group_detail_remark".localized
        case .channelRemark:
            return "group_detail_remark".localized
        case .groupMyAlias:
            return "group_detail_alias_in_group".localized
        case .channelMyAlias:
            return "channel_profile_my_nickname_entry_label".localized
        case .groupJoinRequest:
            return "group_select_join_request_title".localized
        case .groupChangeOwner:
            return "group_transfer_ownership_menu".localized
        case .groupAdmin:
            return "group_manage_admin_menu".localized
        case .channelTransfer:
            return "channel_transfer_ownership_transfer_menu".localized
        case .channelAdmin:
            return "channel_profile_manage_admin_menu".localized
        case .channelBlock:
            return "channel_profile_manage_ban_menu".localized
        case .burnAfterReadTTLSubCell:
            return "chat_disappear_msg_time_disappear_settings".localized
        default:
            return nil
        }
    }

    var functionIcon: UIImage? {
        switch self {
        case .channelQRCode:
            return .groupDetailQrcode
        case .groupQRCode:
            return .groupDetailQrcode
        default:
            return nil
        }
    }
}
