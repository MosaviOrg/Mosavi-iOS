//
//  SettingsService.swift
//  MOSS
//

import Foundation
import MossClientCore
import CrowdinSDK
import MossKit

private let DarkModeFollowSystemKey = "dark_mode_follow_system_cache_key"
private let DarkModeEnableDarkKey = "dark_mode_enable_dark_cache_key"
private let AppLanguageCacheKey = "app_language_cache_key"
private let NotificationSettingsKey = "app_notification_cache_key"
private let ChannelPrivacySettingsKey = "channel_privacy_settings_cache_key"

class SettingsService: MSService {

    // MARK: Dark Mode
    private(set) var _darkModeFollowSystem: Bool = true
    private(set) var _darkModeEnableDark: Bool = false
    func initDarkMode() {
        if KeyValueCache.shared.containsKey(DarkModeFollowSystemKey) {
            _darkModeFollowSystem = KeyValueCache.shared.bool(forKey: DarkModeFollowSystemKey)
        } else {
            _darkModeFollowSystem = true
        }
        if KeyValueCache.shared.containsKey(DarkModeEnableDarkKey) {
            _darkModeEnableDark = KeyValueCache.shared.bool(forKey: DarkModeEnableDarkKey)
        } else {
            _darkModeEnableDark = false
        }
        updateDarkModeCache(followSystem: _darkModeFollowSystem, enableDark: _darkModeEnableDark)
        updateDarkModeUI()
    }

    func updateDarkModeCache(followSystem: Bool?, enableDark: Bool?) {
        if let followSystem {
            _darkModeFollowSystem = followSystem
            KeyValueCache.shared.setBool(followSystem, forKey: DarkModeFollowSystemKey)
        }
        if let enableDark {
            _darkModeEnableDark = enableDark
            KeyValueCache.shared.setBool(enableDark, forKey: DarkModeEnableDarkKey)
        }
    }

    func updateDarkModeUI() {
        if _darkModeFollowSystem {
            UIApplication.mainWindow()?.overrideUserInterfaceStyle = .unspecified
        } else {
            UIApplication.mainWindow()?.overrideUserInterfaceStyle = _darkModeEnableDark ? .dark : .light
        }
    }

    // MARK: Font
    let defaultTextSize = 16.0
    var messageTextSize: CGFloat?

    // MARK: Language
    let defaultLanguage = "en"
    func initLanguage() {
        if KeyValueCache.shared.containsKey(AppLanguageCacheKey),
           let lng = KeyValueCache.shared.string(forKey: AppLanguageCacheKey) {
            // Cache exists locally
            CrowdinSDK.setCurrentLocalization(lng, completion: { _ in })
            /// Update extension language
            extensionService.appLanguage = lng
        } else {
            // No local cache; use the system language
            let systemLanguage = Locale.preferredLocalizations.first!
            if CrowdinSDK.allAvailableLocalizations.contains(systemLanguage) {
                // The current system language is supported and can be used
                _updateAppLanguage(lng: systemLanguage)
            } else {
                // The current system language is not supported; default to English
                _updateAppLanguage(lng: defaultLanguage)
            }
        }
    }
    
    func _updateAppLanguage(lng: String) {
        KeyValueCache.shared.setObject(lng, forKey: AppLanguageCacheKey)
        CrowdinSDK.setCurrentLocalization(lng, completion: { _ in })

        /// Update extension language
        extensionService.appLanguage = lng
    }

    func setAppLanguage(_ language: String, completion: @escaping (Error?) -> Void) {
        KeyValueCache.shared.setObject(language, forKey: AppLanguageCacheKey)
        extensionService.appLanguage = language
        CrowdinSDK.setCurrentLocalization(language) { error in
            DispatchQueue.main.async {
                NotificationCenter.default.post(name: AppLanguageDidChangedNotification, object: nil)
                completion(error)
            }
        }
    }

    // MARK: Notification
    func getNotificationSettings() -> NotificationSettings {
        if KeyValueCache.shared.containsKey(NotificationSettingsKey),
            let data = KeyValueCache.shared.data(forKey: NotificationSettingsKey) {
            do {
                let settings = try JSONDecoder().decode(NotificationSettings.self, from: data)
                return settings
            } catch {
                MSLogger.error("getNotificationSettings error: \(error)")
                return NotificationSettings()
            }
        } else {
            let defaultSettings = NotificationSettings()
            setNotificationSettings(settings: defaultSettings)
            return defaultSettings
        }
    }

    func setNotificationSettings(settings: NotificationSettings) {
        do {
            let data = try JSONEncoder().encode(settings)
            KeyValueCache.shared.setObject(data, forKey: NotificationSettingsKey)
            // Update App-Extension settings
            extensionService.updateEnableShowPreviewText(enable: settings.enableShowPreviewText)
        } catch {
            MSLogger.error("setNotificationSettings error: \(error)")
        }
    }

    // MARK: Channel Privacy
    func getChannelPrivacySettings() -> ChannelPrivacySettings {
        if KeyValueCache.shared.containsKey(ChannelPrivacySettingsKey),
           let data = KeyValueCache.shared.data(forKey: ChannelPrivacySettingsKey) {
            do {
                let settings = try JSONDecoder().decode(ChannelPrivacySettings.self, from: data)
                return settings
            } catch {
                MSLogger.error("getChannelPrivacySettings error: \(error)")
                return ChannelPrivacySettings()
            }
        } else {
            let defaultSettings = ChannelPrivacySettings()
            setChannelPrivacySettings(settings: defaultSettings)
            return defaultSettings
        }
    }

    func setChannelPrivacySettings(settings: ChannelPrivacySettings) {
        do {
            let data = try JSONEncoder().encode(settings)
            KeyValueCache.shared.setObject(data, forKey: ChannelPrivacySettingsKey)
            NotificationCenter.default.post(name: ChannelPrivacySettingsDidChangedNotification, object: nil)
        } catch {
            MSLogger.error("setChannelPrivacySettings error: \(error)")
        }
    }
}
