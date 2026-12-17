//
//  SettingsCellType.swift
//  MOSS
//

import MossClientUI
import Foundation

enum SettingsCellType: CaseIterable {
    // Root
    case account
    case notification
    case general
    case privacy
    case relayManagement
    case about
    case switchAccount
    case logout
    case gitInfo

    // Second
    case deleteAccount
    case language
    case darkMode
    case textSize
    case clearCache
    case blockList
    case channelPrivacySettings

    var cellClass: BaseTableViewCell.Type {
        switch self {
        case .gitInfo:
            return SettingsGitInfoCell.self
        default:
            return SettingsCell.self
        }
    }

    var cellIdentifier: String {
        return cellClass.cellIdentifier
    }

    var title: String {
        switch self {
        case .account:
            return "settings_account_title".localized
        case .general:
            return "settings_general".localized
        case .about:
            return "settings_about_menu_title".localized
        case .switchAccount:
            return "multi_account_switch".localized
        case .logout:
            return "settings_account_sign_out".localized
        case .gitInfo:
            return "Git Info"
        case .notification:
            return "settings_notification".localized
        case .privacy:
            return "settings_privacy".localized
        case .relayManagement:
            return "settings_relays_title".localized
        case .deleteAccount:
            return "delete_account".localized
        case .language:
            return "settings_language_title".localized
        case .darkMode:
            return "settings_dark_mode_title".localized
        case .textSize:
            return "settings_text_size_title".localized
        case .clearCache:
            return "Clear Cache"
        case .blockList:
            return "settings_blocked_list".localized
        case .channelPrivacySettings:
            return "settings_privacy_channel_privacy_settings_title".localized
        }
    }

    var desc: String? {
        switch self {
        case .about:
            let version = UIApplication.versionName() ?? "Unknown"
            let bundleVersion = UIApplication.bundleVersion() ?? "Unknown"
            return "\(version)(\(bundleVersion))"
        case .language:
            let currLng = SettingsServiceInstance.appLanguage
            if let title = LanguageCellType(rawValue: currLng)?.cellTitle {
                return title
            }
            return nil
        case .darkMode:
            let settingsService = SettingsServiceInstance
            if settingsService.darkModeEnableFollowSystem {
                return "settings_dark_mode_automatic".localized
            } else {
                return settingsService.darkModeEnableDark ?
                "settings_dark_mode_enabled".localized :
                "settings_dark_mode_disabled".localized
            }
        default:
            return nil
        }
    }

    var titleAlignment: NSTextAlignment {
        switch self {
        case .logout, .switchAccount:
            return .center
        default:
            return .left
        }
    }

    var hiddenArrow: Bool {
        switch self {
        case .logout, .switchAccount:
            return true
        default:
            return false
        }
    }

    var titleColor: UIColor {
        if self == .deleteAccount {
            return .error6
        }
        return .textColorPrimary
    }

    var hiddenSeparator: Bool {
        switch self {
        case .notification,
             .general,
             .privacy,
             .language,
             .darkMode,
             .textSize,
             .relayManagement,
             .blockList:
            return false
        default:
            return true
        }
    }
}
