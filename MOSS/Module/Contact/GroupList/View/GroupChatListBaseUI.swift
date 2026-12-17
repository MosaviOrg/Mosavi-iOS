//
//  GroupChatListBaseUI.swift
//  MOSS
//

import MossClientUI
import Foundation

enum GroupChatListCellType: CaseIterable {
    case search
    case group
    case multiGroup
    case count

    var cellHeight: CGFloat {
        switch self {
        case .search:
            return GroupChatListBaseUI.SearchCellHeight
        case .group, .multiGroup:
            return GroupChatListBaseUI.GroupCellHeight
        case .count:
            return GroupChatListBaseUI.CountCellHeight
        }
    }

    var cellClass: BaseTableViewCell.Type {
        switch self {
        case .search:
            return GroupChatListSearchCell.self
        case .group:
            return GroupChatListGroupCell.self
        case .multiGroup:
            return GroupChatListMultiGroupCell.self
        case .count:
            return GroupChatListCountCell.self
        }
    }

    var cellIdentifier: String {
        return cellClass.cellIdentifier
    }
}

struct GroupChatListBaseUI {
    static let SearchCellHeight = 54.0
    static let GroupCellHeight = 54.0
    static let CountCellHeight = 36.0

    static let searchLRPadding = 8.0
    static let searchHeight = 32.0

    static let lrPadding = 16.0
    static let avatarWH = 38.0
}
