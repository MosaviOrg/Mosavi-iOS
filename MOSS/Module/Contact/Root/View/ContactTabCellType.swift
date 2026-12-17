//
//  ContactTabCellType.swift
//  MOSS
//

import MossClientUI

enum ContactTabCellType: CaseIterable {
    case search
    case newFriends
    case groupChats
    case channelChats

    case tags
    case user
    case multiUser
    case userCount
    case block

    var cellHeight: CGFloat {
        switch self {
        case .search:
            return ContactTabBaseUI.SearchCellHeight
        case .newFriends, .groupChats, .channelChats, .tags:
            return ContactTabBaseUI.FunctionCellHeight
        case .user, .multiUser:
            return ContactTabBaseUI.UserCellHeight
        case .userCount:
            return ContactTabBaseUI.CountCellHeight
        case .block:
            return ContactTabBaseUI.BlockCellHeight
        }
    }

    var cellClass: BaseTableViewCell.Type {
        switch self {
        case .search:
            return ContactTabSearchCell.self
        case .newFriends, .groupChats, .channelChats, .tags:
            return ContactTabFunctionCell.self
        case .user:
            return ContactTabUserCell.self
        case .multiUser:
            return ContactTabMultiSelectUserCell.self
        case .userCount:
            return ContactTabUserCountCell.self
        case .block:
            return ContactTabBlockCell.self
        }
    }

    var cellIdentifier: String {
        return cellClass.cellIdentifier
    }
}
