//
//  SettingsAboutCellType.swift
//  MOSS
//

import MossClientUI

enum SettingsAboutCellType: CaseIterable {
    case version

    var title: String {
        switch self {
        case .version:
            return "settings_about_v_info_update_title".localized
        }
    }

    var cellClass: BaseTableViewCell.Type {
        switch self {
        case .version:
            return SettingsAboutVersionCell.self
        }
    }

    var cellIdentifier: String {
        return cellClass.cellIdentifier
    }

    var showTopSeparator: Bool {
        switch self {
        case .version:
            return true
        }
    }

    var cellHeight: CGFloat {
        return 54
    }
}
