//
//  ContactConfirmBaseUI.swift
//  MOSS
//

import Foundation

enum ContactConfirmCellType: CaseIterable {
    case aliasTitle
    case alias
    
    var cellClass: UITableViewCell.Type {
        switch self {
        case .alias:
            return ContactConfirmAliasCell.self
        case .aliasTitle:
            return ContactConfirmTitleCell.self
        }
    }
    
    var cellIdentifier: String {
        switch self {
        case .alias:
            return ContactConfirmAliasCell.cellIdentifier
        case .aliasTitle:
            return ContactConfirmTitleCell.cellIdentifier
        }
    }
    
    var cellHeight: CGFloat {
        switch self {
        case .aliasTitle:
            return ContactConfirmBaseUI.TitleCellHeight
        case .alias:
            return ContactConfirmBaseUI.AliasCellHeight
        }
    }
    
    var cellTitle: String? {
        switch self {
        case .aliasTitle:
            return "alias_title".localized
        default:
            return nil
        }
    }
}

struct ContactConfirmBaseUI {
    static let TitleCellHeight = 44.0
    static let AliasCellHeight = 48.0
    
    static let titleLeftOffset = 24.0
    static let titleBottomOffset = 4.0
    
    static let contentLROffset = 16.0
}
