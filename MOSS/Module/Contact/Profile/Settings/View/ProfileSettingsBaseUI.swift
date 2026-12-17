//
//  ProfileSettingsBaseUI.swift
//  MOSS
//

import Foundation

enum ProfileSettingsCellType: CaseIterable {
    case editContact
    case shareContact
    case block
    case report
    case delete
    case separator

    var cellClass: UITableViewCell.Type {
        switch self {
        case .editContact, .shareContact, .report:
            return ProfileSettingsBaseCell.self
        case .block:
            return ProfileSettingsSwitchCell.self
        case .delete:
            return ProfileSettingsRedTitleCell.self
        case .separator:
            return UITableViewCell.self
        }
    }

    var cellIdentifier: String {
        switch self {
        case .editContact, .shareContact, .report:
            return ProfileSettingsBaseCell.cellIdentifier
        case .block:
            return ProfileSettingsSwitchCell.cellIdentifier
        case .delete:
            return ProfileSettingsRedTitleCell.cellIdentifier
        case .separator:
            return "ProfileSettingsSeparatorCell"
        }
    }

    var cellHeight: CGFloat {
        if self == .separator {
            return 8.0
        }
        return ProfileSettingsBaseUI.CellHeight
    }

    var cellTitle: String {
        switch self {
        case .editContact:
            return "edit_contacts_title".localized
        case .shareContact:
            return "profile_settings_share_contact".localized
        case .block:
            return "block_button".localized
        case .report:
            return "report_button".localized
        case .delete:
            return "delete_contact_button".localized
        default:
            return ""
        }
    }
}

struct ProfileSettingsBaseUI {
    static let CellHeight = 54.0

    static let contentLROffset = 16.0
    static let arrowIconWH = 24.0
}
