//
//  MineTabBaseUI.swift
//  MOSS
//

import MossClientUI
import Foundation
import MossKit

protocol MineTabCellAction {
    func didSelectCell()
}

enum MineTabCellType: CaseIterable {
    case block
    case header
    case pubkey
    case qrcode
    case settings
    case feedback

    var cellClass: BaseTableViewCell.Type {
        switch self {
        case .block:
            return BaseTableViewCell.self
        case .header:
            return MineTabHeaderCell.self
        case .pubkey:
            return MineTabPubkeyCell.self
        case .qrcode:
            return MineTabQRCodeCell.self
        case .settings, .feedback:
            return MineTabSettingsCell.self
        }
    }

    var cellIdentifier: String {
        return cellClass.cellIdentifier
    }

    var cellHeight: CGFloat {
        switch self {
        case .block:
            return MineTabBaseUI.extraCellHeight
        case .header:
            return MineTabBaseUI.headerHeight
        default:
            return MineTabBaseUI.cellHeight
        }
    }

    var cellTitle: String? {
        switch self {
        case .settings:
            return "settings_preferences_menu".localized
        case .feedback:
            return "settings_feedback".localized
        default:
            return nil
        }
    }

    var cellLeftIcon: UIImage? {
        switch self {
        case .settings:
            return .minetabSettings24
        case .feedback:
            return .settingsFeedback
        default:
            return nil
        }
    }
}

struct MineTabBaseUI {
    static let headerTopPadding = SAFE_AREA_INSETS.top + 44.0
    static let headerHeight = 96.0
    static let cellHeight = 54.0
    static let extraCellHeight = 8.0
    
    static let avatarWH = 80.0
    static let contentLROffset = 16
    static let imageWH = 44.0
    static let iconWH = 24.0
}
