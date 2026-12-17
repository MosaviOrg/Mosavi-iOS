//
//  SettingsNotificationDefines.swift
//  MOSS
//

import MossClientUI
import Foundation

enum SettingsNotificationCellType {
    case header
    case systemNotification
    case showPreviewText
    case footer

    var cellText: String {
        switch self {
        case .header:
            return "settings_push_notification".localized
        case .systemNotification:
            return "settings_notification_system_text".localized
        case .showPreviewText:
            return "settings_notification_preview".localized
        case .footer:
            return "settings_notification_to_on".localized
        }
    }

    var cellClass: BaseTableViewCell.Type {
        return SettingsNotificationCell.self
    }

    var cellIdentifier: String {
        return cellClass.cellIdentifier
    }

    var cellHeight: CGFloat {
        switch self {
        case .header, .footer:
            return 40.0
        case .systemNotification, .showPreviewText:
            return SettingsBaseUI.baseCellHeight
        }
    }
}

protocol SettingsNotificationCellDelegate: AnyObject {
    func cellSwitchDidChanged(cell: SettingsNotificationCell, isOn: Bool)
}
