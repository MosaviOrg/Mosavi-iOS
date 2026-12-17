//
//  ChatAdminListMemberCellType.swift
//  MOSS
//

import MossClientUI

enum ChatAdminListMemberCellType: CaseIterable {
    case add
    case member
    case memberRemove

    var cellClass: BaseTableViewCell.Type {
        switch self {
        case .add:
            return ChatAdminListAddCell.self
        case .member, .memberRemove:
            return ChatAdminListMemberCell.self
        }
    }

    var cellIdentifier: String {
        return cellClass.cellIdentifier
    }

    var cellHeight: CGFloat {
        return 54.0
    }
}
