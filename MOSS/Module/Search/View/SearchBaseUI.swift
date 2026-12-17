//
//  SearchBaseUI.swift
//  MOSS
//

import MossClientUI
import Foundation

enum SearchResultCellType: CaseIterable {
    case contactTitle
    case groupTitle
    case channelJoinedTitle
    case channelUnjoinedTitle
    case chatTitle
    case messageTitle
    case contact
    case multiContact
    case group
    case multiGroup
    case channel
    case channelUnjoined
    case multiChannel
    case chat
    case message
    case contactMore
    case groupMore
    case channelJoinedMore
    case channelUnjoinedMore
    case chatMore
    case chatInfo
    case pubkey
    case block
    case empty

    var cellClass: BaseTableViewCell.Type {
        switch self {
        case .contactTitle, .groupTitle, .channelJoinedTitle, .channelUnjoinedTitle, .chatTitle, .messageTitle:
            return SearchResultTitleCell.self
        case .contact, .group, .channel, .channelUnjoined:
            return SearchResultContactCell.self
        case .multiContact, .multiGroup, .multiChannel:
            return SearchResultMultiContactCell.self
        case .chat:
            return SearchResultChatCell.self
        case .message:
            return SearchResultMessageCell.self
        case .contactMore, .groupMore, .channelJoinedMore, .channelUnjoinedMore, .chatMore:
            return SearchResultMoreCell.self
        case .chatInfo:
            return SearchResultChatInfoCell.self
        case .pubkey:
            return SearchResultPubkeyCell.self
        case .block:
            return SearchResultBlockCell.self
        case .empty:
            return SearchResultEmptyCell.self
        }
    }

    var cellIdentifier: String {
        return cellClass.cellIdentifier
    }

    var cellHeight: CGFloat {
        switch self {
        case .contactTitle, .groupTitle, .channelJoinedTitle, .channelUnjoinedTitle, .chatTitle, .messageTitle,
                .contactMore, .groupMore, .channelJoinedMore, .channelUnjoinedMore, .chatMore:
            return SearchBaseUI.Cell.titleHeight
        case .contact, .multiContact, .group, .multiGroup, .channel, .channelUnjoined, .multiChannel, .chatInfo, .pubkey:
            return SearchBaseUI.Cell.contactHeight
        case .chat, .message:
            return SearchBaseUI.Cell.chatHeight
        case .block:
            return SearchBaseUI.Cell.blockHeight
        case .empty:
            return SearchBaseUI.Cell.emptyHeight
        }
    }

    var isBiz: Bool {
        switch self {
        case .contact, .multiContact, .group, .multiGroup, .channel, .channelUnjoined, .multiChannel, .chat, .message:
            return true
        default:
            return false
        }
    }
}

struct SearchBaseUI {
    struct Bar {
        static let height = 54.0
        static let searchHeight = 32.0
        static let searchLRPadding = 8.0
        static let backIconWH = 24.0
    }

    struct Cell {
        static let contactHeight = 54.0
        static let chatHeight = 70.0
        static let titleHeight = 26.0
        static let blockHeight = 8.0
        static let emptyHeight = 120.0

        static let lrPadding = 16.0
        static let avatarWH = 38.0

        static let iconWH = 24.0
    }
}
