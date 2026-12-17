//
//  DiscoverTabBaseUI.swift
//  MOSS
//

import MossClientUI
import MossKit

enum DiscoverTabCellType: CaseIterable {
    case moments

    var cellHeight: CGFloat {
        return DiscoverTabBaseUI.discoverTabCellHeight
    }

    var cellClass: BaseTableViewCell.Type {
        switch self {
        case .moments:
            return DiscoverTabMomentsCell.self
        }
    }

    var cellIdentifier: String {
        return cellClass.cellIdentifier
    }
}

struct DiscoverTabBaseUI {
    static let headerTopPadding = SAFE_AREA_INSETS.top + 44
    static let discoverTabCellHeight: CGFloat = 54
    static let discoverTabCellMarginLR: CGFloat = 16
}
