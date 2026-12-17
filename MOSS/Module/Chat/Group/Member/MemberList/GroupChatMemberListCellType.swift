//
//  GroupChatMemberList.swift
//  MOSS
//

import MossClientUI
import Foundation
import MossKit

enum GroupChatMemberListCellType: CaseIterable {
    case search
    case user
    case add
    case remove
    case share

    var cellClass: BaseCollectionViewCell.Type {
        switch self {
        case .search:
            return GroupChatMemberListSearchCell.self
        case .user:
            return GroupChatMemberListUserCell.self
        case .add, .remove, .share:
            return GroupChatMemberListFunctionCell.self
        }
    }

    var cellIdentifier: String {
        return cellClass.cellIdentifier
    }

    var cellHeight: CGFloat {
        switch self {
        case .search:
            return ChatBaseUI.Member.SearchCellHeight
        case .user, .add, .remove, .share:
            return ChatBaseUI.Member.ListUserHeight
        }
    }

    var cellWidth: CGFloat {
        switch self {
        case .search:
            return SCREEN_WIDTH
        case .user, .add, .remove, .share:
            return ChatBaseUI.Member.ListUserWidth
        }
    }
}

extension ChatBaseUI.Member {
    static let ListTBPadding = 10.0
    static let ListLRPadding = 8.0

    static let ListUserHeight = 66.0
    static let ListUserWidth = 48.0
    static let ListUserOffset = 20.0
}
