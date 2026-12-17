//
//  ChatForwardCellType.swift
//  MOSS
//

import MossClientUI

enum ChatForwardCellType: CaseIterable {
    case chat
    case stickyChat
    case contact
    case group
    case channel
    case header
    case search

    var cellClass: BaseTableViewCell.Type {
        switch self {
        case .search:
            return ChatForwardListSearchCell.self
        case .chat, .stickyChat:
            return ChatForwardListCell.self
        case .contact, .group, .channel:
            return ChatForwardListMenuCell.self
        case .header:
            return ChatForwardListHeader.self
        }
    }

    var cellIdentifier: String {
        return cellClass.cellIdentifier
    }

    var cellHeight: CGFloat {
        switch self {
        case .chat, .contact, .group, .channel, .stickyChat:
            return 54.0
        case .header:
            return 32.0
        case .search:
            return 50.0
        }
    }
}
