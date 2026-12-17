//
//  ChatMessageTopDefine.swift
//  MOSS
//

import MossClientUI
import Foundation

enum ChatMessageTopCellType: CaseIterable {
    case request
    case notification
    case channelNotification
    case groupCall
    case groupCallDetail
    case groupChangeOwner
    case channelChangeOwner

    var cellHeight: CGFloat {
        switch self {
        case .request, .notification, .channelNotification, .groupCall, .groupChangeOwner, .channelChangeOwner:
            return ChatMessageTopBaseUI.titleCellHeight
        case .groupCallDetail:
            return ChatMessageTopBaseUI.groupCallCellHeight
        }
    }

    var cellClass: BaseTableViewCell.Type {
        switch self {
        case .request, .notification, .channelNotification, .groupChangeOwner, .channelChangeOwner:
            return ChatMessageTopTitleCell.self
        case .groupCall, .groupCallDetail:
            return ChatMessageTopGroupCallCell.self
        }
    }

    var cellIdentifier: String {
        return cellClass.cellIdentifier
    }

    var cellIcon: UIImage? {
        switch self {
        case .request:
            return .messageTopRequest
        case .notification, .channelNotification:
            return .messageTopNotice
        case .groupCall, .groupCallDetail:
            return .messageTopGroupCall
        case .groupChangeOwner, .channelChangeOwner:
            return .messageTopChange
        }
    }

    var cellTitle: String? {
        switch self {
        case .request:
            return "message_tag_alarm_join_request".localized
        case .notification:
            return "message_tag_alarm_group_notice".localized
        case .channelNotification:
            return "channel_profile_announcement_entry_label".localized
        case .groupChangeOwner:
            return "group_chat_group_transfer_ownership_invitation_banner".localized
        case .channelChangeOwner:
            return "channel_chat_channel_transfer_ownership_invitation_banner".localized
        default:
            return nil
        }
    }
}

struct ChatMessageTopBaseUI {
    static let titleCellHeight = 48.0
    static let groupCallCellHeight = 134.0
    static let groupCallMemberHeight = 74.0

    static let containerLRPadding = 8.0

    static let iconWH = 24.0
    static let iconLRPadding = 16.0
    static let iconOffset = 8.0
}
