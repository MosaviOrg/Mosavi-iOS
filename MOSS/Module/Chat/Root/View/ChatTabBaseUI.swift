//
//  ChatTabBaseUI.swift
//  MOSS
//

import Foundation

enum ChatTabCellType: CaseIterable {
    case search
    case chat

    var cellHeight: CGFloat {
        switch self {
        case .search:
            return ChatTabBaseUI.Cell.searchHeight
        case .chat:
            return ChatTabBaseUI.Cell.chatHeight
        }
    }

    var cellClass: UITableViewCell.Type {
        switch self {
        case .search:
            return ChatTabSearchCell.self
        case .chat:
            return ChatTabChatCell.self
        }
    }

    var cellIdentifier: String {
        switch self {
        case .search:
            return ChatTabSearchCell.cellIdentifier
        case .chat:
            return ChatTabChatCell.cellIdentifier
        }
    }
}

struct ChatTabBaseUI {
    struct Cell {
        static let searchHeight = 54.0
        static let chatHeight = 72.0
        static let stickyHeight = 40.0
    }

    struct Search {
        static let height = 32.0
        static let padding = 8.0
    }

    struct Chat {
        static let lrPadding = 16.0
        static let avatarWH = 48.0
        static let avatarTopOffset = 12.0

        static let textLeftOffset = 10.0
        static let nameHeight = 24.0
        static let descHeight = 18.0

        static let iconWH = 16.0
    }

    struct Sticky {
        static let lrPadding = 16.0
        static let offset = 8.0
        static let iconWH = 24.0
    }
}
