//
//  ChatBaseUI.swift
//  MOSS
//

import MossClientUI
import Foundation

enum ChatMemberListCellType: CaseIterable {
    case search
    case user
    case searchEmpty
    case mentionAll

    var cellHeight: CGFloat {
        switch self {
        case .search:
            return ChatBaseUI.Member.SearchCellHeight
        case .user:
            return ChatBaseUI.Member.UserCellHeight
        case .searchEmpty:
            return ChatBaseUI.Member.SearchEmptyCellHeight
        case .mentionAll:
            return ChatBaseUI.Member.FunctionCellHeight
        }
    }

    var cellClass: BaseTableViewCell.Type {
        switch self {
        case .search:
            return ChatMemberListSearchCell.self
        case .user:
            return ChatMemberListUserCell.self
        case .searchEmpty:
            return ChatMemberListSearchEmptyCell.self
        case .mentionAll:
            return ChatMemberListMentionAllCell.self
        }
    }

    var cellIdentifier: String {
        return cellClass.cellIdentifier
    }
}

enum ChatMemberListSectionType {
    case function
    case latin
    case noLatin

    var headerHeight: CGFloat {
        switch self {
        case .function:
            return 0.0
        case .latin, .noLatin:
            return ChatBaseUI.Member.HeaderHeight
        }
    }

    var footerHeight: CGFloat {
        return ChatBaseUI.Member.FooterHeight
    }
}

struct ChatBaseUI {
    struct Member {
        static let SearchCellHeight = 54.0
        static let UserCellHeight = 54.0
        static let SearchEmptyCellHeight = 120.0
        static let FunctionCellHeight = 54.0

        static let HeaderHeight = 32.0
        static let FooterHeight = 0.0

        static let searchOffset = 8.0
        static let searchHeight = 32.0
        static let searchResultTitleHeight = 44.0

        static let contentLROffset = 16.0
        static let userSelectIconWH = 20.0
        static let avatarOffset = 16.0
        static let avatarWH = 38.0
    }

    struct Notice {
        static let headerHeight = 50.0
        static let avatarWH = 38.0
        static let lrPadding = 28.0
        static let footerHeight = 16.0
    }

    struct Detail {
        static let avatarWH = 48.0
    }
}
