//
//  AccountManagerCellType.swift
//  MOSS
//

import MossClientUI
import MossKit

enum AccountManagerCellType: CaseIterable {
    case header
    case editedHeader
    case updateHeader
    case account
    case add

    static let defaultCellHeight: CGFloat = 76
    static let cellSpacingHeight: CGFloat = 8

    var cellClass: BaseTableViewCell.Type {
        switch self {
        case .header:
            return AccountManagerHeaderView.self
        case .editedHeader:
            return AccountManagerEditedHeader.self
        case .updateHeader:
            return AccountManagerUpdateHeader.self
        case .account:
            return AccountManagerCell.self
        case .add:
            return AccountManagerAddCell.self
        }
    }

    var cellIdentifier: String {
        return cellClass.cellIdentifier
    }

    func cellHeight(viewWidth width: CGFloat) -> CGFloat {
        switch self {
        case .header:
            return AccountManagerHeaderView.cellHeight(viewWidth: width)
        case .editedHeader:
            return AccountManagerEditedHeader.cellHeight(viewWidth: width)
        case .updateHeader:
            return AccountManagerUpdateHeader.cellHeight(viewWidth: width)
        default:
            // Built-in cell spacing + cell height
            return AccountManagerCellType.defaultCellHeight + AccountManagerCellType.cellSpacingHeight
        }
    }
}

struct AccountManagerBaseUI {
    struct Header {
        static let imageSize: CGFloat = 80
        static let titleMarginTop: CGFloat = 10
        static let titleMarginBottom: CGFloat = 20
        static let borderViewWidth: CGFloat = 200

        static let titleFont: UIFont = .pingFangSemibold(ofSize: .headlineSmall)
        static let editDescFont: UIFont = .pingFangRegular(ofSize: .bodySmall)
        static let updateDescFont: UIFont = .pingFangRegular(ofSize: .bodyMedium)
    }
}
