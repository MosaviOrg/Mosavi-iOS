//
//  SettingsServiceProtocol.swift
//  MOSS
//

import MossNostrKit
import MossKit

/// Posted after dark mode changes; includes whether it follows the system and whether dark mode is enabled
let DarkModeDidChangedNotification = Notification.Name("dark_mode_did_changed")

/// Posted after the app language changes
let AppLanguageDidChangedNotification = Notification.Name("app_language_did_changed")
/// Posted after channel privacy settings change
let ChannelPrivacySettingsDidChangedNotification = Notification.Name("channel_privacy_settings_did_changed")

struct NotificationSettings: Codable {
    /// Default is true
    var enableShowPreviewText: Bool = true
}

struct ChannelPrivacySettings: Codable {
    /// Whether my permission is required before I am added to a channel; true by default
    var inviteNeedApproval: Bool = true
}

/// Service Protocol of settings(darkmode / language / notification ...)
protocol SettingsServiceProtocol: MSServiceProtocol {

    /// DarkMode follow system or not
    var darkModeEnableFollowSystem: Bool { get }

    /// When not follow system, enable dark or not
    var darkModeEnableDark: Bool { get }
    
    /// Current app UI interface is dark or not
    var isDarkInterfaceStyle: Bool { get }

    /// Settings cache: current app Language
    var appLanguage: String { get set }

    /// Settings cache: current app Text Size
    var appTextSize: CGFloat { get set }
    
    /// Settings-Notification, enable show preview text
    var notificationSettings: NotificationSettings { get set }

    /// Settings-Channel privacy
    var channelPrivacySettings: ChannelPrivacySettings { get set }

    /// Register service after app launch
    func appRegisterService()

    /// Change the app language and call completion after the UI refresh finishes.
    func setAppLanguage(_ language: String, completion: @escaping (Error?) -> Void)

    /// Update dark mode
    /// - Parameters:
    ///   - followSystem: followSystem, not valid if is nil
    ///   - enableDark: enableDark, not valid if is nil
    func updateDarkMode(followSystem: Bool?, enableDark: Bool?)

    /// Present feedback view controller
    /// - Parameter keyPair: user keypair, default is nil which means use current account keypair
    func presentFeedback(keyPair: KeyPair?)
}

var SettingsServiceInstance = ServiceCenter.shared.getServiceInstance(SettingsServiceProtocol.self)!
