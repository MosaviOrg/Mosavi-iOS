//
//  ChatDetailCellType.swift
//  MOSS
//

import MossClientUI

enum ChatDetailCellType: CaseIterable {
    // Common cell type
    case block
    case searchHistoty
    case mute
    case sticky
    case clearHistory
    case report
    case burnAfterReadTTL
    case burnAfterReadTTLSubCell

    // Below is DM chat
    case user

    // Below is group chat
    case groupMember
    case groupMoreMember
    case groupInfo
    case groupQRCode
    case groupNotice
    case groupManage
    case groupRemark
    case groupSaveToContacts
    case groupMyAlias
    case groupOnScreenNames
    case groupLeave
    case groupAllowShare
    case groupRequiresReview
    case groupJoinRequest
    case groupChangeOwner
    case groupAdmin
    case groupDisband
    case groupDelete

    // Below is channel chat
    case channelMember
    case channelInfo
    case channelQRCode
    case channelNotice
    case channelManage
    case channelRemark
    case channelMyAlias
    case channelSaveToContacts
    case channelOnScreenNames
    case channelLeave
    case channelDelete
    case channelPublicSearch
    case channelTransfer
    case channelAdmin
    case channelAllMute
    case channelBlock
    case channelDisband

    var cellHeight: CGFloat {
        switch self {
        case .block:
            return ChatDetailBaseUI.Cell.blockHeight
        case .user, .groupMember:
            return ChatDetailBaseUI.Cell.userHeight
        case .groupAllowShare:
            return ChatDetailBaseUI.Cell.baseHeight + 24.0
        case .groupRequiresReview:
            return ChatDetailBaseUI.Cell.baseHeight + 44.0
        case .channelPublicSearch:
            return ChatDetailBaseUI.Cell.baseHeight + 24.0
        default:
            return ChatDetailBaseUI.Cell.baseHeight
        }
    }

    var cellClass: BaseTableViewCell.Type {
        switch self {
        case .block:
            return ChatDetailBlockCell.self
        case .user:
            return ChatDetailUserCell.self
        case .groupMember:
            return ChatDetailMemberCell.self
        case .groupMoreMember:
            return ChatDetailMoreMemberCell.self
        case .groupNotice:
            return ChatDetailNoticeCell.self
        case .channelNotice:
            return ChatDetailNoticeCell.self
        case .groupLeave, .groupDisband, .groupDelete, .channelLeave, .channelDelete, .channelDisband:
            return ChatDetailGroupLeaveCell.self
        case .mute, .sticky, .groupSaveToContacts, .groupOnScreenNames, .groupAllowShare, .groupRequiresReview, .burnAfterReadTTL, .channelSaveToContacts, .channelOnScreenNames, .channelPublicSearch, .channelAllMute:
            return ChatDetailSwitchCell.self
        default:
            return ChatDetailFunctionCell.self
        }
    }

    var cellIdentifier: String {
        return cellClass.cellIdentifier
    }

    var isSubCell: Bool {
        switch self {
        case .burnAfterReadTTLSubCell:
            return true
        default:
            return false
        }
    }
}
