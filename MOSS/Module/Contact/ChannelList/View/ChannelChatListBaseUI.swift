//
//  ChannelChatListBaseUI.swift
//  MOSS
//

import MossClientUI
import Foundation

enum ChannelChatListCellType: CaseIterable {
    case search
    case channel
    case multiChannel
    case count

    var cellHeight: CGFloat {
        switch self {
        case .search:
            return ChannelChatListBaseUI.SearchCellHeight
        case .channel, .multiChannel:
            return ChannelChatListBaseUI.ChannelCellHeight
        case .count:
            return ChannelChatListBaseUI.CountCellHeight
        }
    }

    var cellClass: BaseTableViewCell.Type {
        switch self {
        case .search:
            return ChannelChatListSearchCell.self
        case .channel:
            return ChannelChatListChannelCell.self
        case .multiChannel:
            return ChannelChatListMultiChannelCell.self
        case .count:
            return ChannelChatListCountCell.self
        }
    }

    var cellIdentifier: String {
        return cellClass.cellIdentifier
    }
}

struct ChannelChatListBaseUI {
    static let SearchCellHeight = 54.0
    static let ChannelCellHeight = 54.0
    static let CountCellHeight = 36.0

    static let searchLRPadding = 8.0
    static let searchHeight = 32.0

    static let lrPadding = 16.0
    static let avatarWH = 38.0
}
