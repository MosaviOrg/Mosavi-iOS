//
//  SettingsService+Protocol.swift
//  MOSS
//

import CrowdinSDK
import MossClientCore
import MossKit
import MossNostrKit

private let AppTextSizeCacheKey = "app_text_size_cache_key"

extension SettingsService: SettingsServiceProtocol {
    func onServiceInit() {}

    var darkModeEnableFollowSystem: Bool {
        return _darkModeFollowSystem
    }

    var darkModeEnableDark: Bool {
        return _darkModeEnableDark
    }

    var isDarkInterfaceStyle: Bool {
        if darkModeEnableFollowSystem {
            return UITraitCollection.current.userInterfaceStyle == .dark
        }
        return darkModeEnableDark
    }

    var appTextSize: CGFloat {
        get {
            if messageTextSize == nil {
                if KeyValueCache.shared.containsKey(AppTextSizeCacheKey) {
                    messageTextSize = CGFloat(KeyValueCache.shared.int64(forKey: AppTextSizeCacheKey))
                } else {
                    messageTextSize = defaultTextSize
                }
            }
            return messageTextSize ?? defaultTextSize
        }
        set {
            messageTextSize = newValue
            KeyValueCache.shared.setInt64(Int64(newValue), forKey: AppTextSizeCacheKey)
        }
    }

    var appLanguage: String {
        get {
            return CrowdinSDK.currentLocalization ?? defaultLanguage
        }
        set {
            _updateAppLanguage(lng: newValue)
            NotificationCenter.default.post(name: AppLanguageDidChangedNotification, object: nil)
        }
    }

    // MARK: Notification
    var notificationSettings: NotificationSettings {
        get { getNotificationSettings() }
        set { setNotificationSettings(settings: newValue) }
    }

    var channelPrivacySettings: ChannelPrivacySettings {
        get { getChannelPrivacySettings() }
        set { setChannelPrivacySettings(settings: newValue) }
    }

    func appRegisterService() {
        MSLogger.info("SettingsService appRegisterService")
        initDarkMode()
        initLanguage()
        addObserver()
        appStatusListener.addDelegate(self)
        triggerMyPreferencesSync()
    }

    func updateDarkMode(followSystem: Bool?, enableDark: Bool?) {
        MSLogger.info("SettingsService updateDarkMode followSystem: \(String(describing: followSystem)), enableDark: \(String(describing: enableDark))")
        updateDarkModeCache(followSystem: followSystem, enableDark: enableDark)
        updateDarkModeUI()
        NotificationCenter.default.post(name: DarkModeDidChangedNotification, object: nil)
    }

    func presentFeedback(keyPair: KeyPair?) {
        let pubkey = keyPair?.publicKeyHex ?? ""
        MSLogger.info("SettingsService presentFeedback pubkey: \(pubkey)")
        guard let feedbackVC = SettingsFeedbackViewController(keyPair: keyPair) else {
            return
        }
        feedbackVC.modalPresentationStyle = .fullScreen
//        let navController = UINavigationController(rootViewController: feedbackVC)
//        navController.modalPresentationStyle = .fullScreen
        Responder.topViewController?.present(feedbackVC, animated: true, completion: nil)
    }
}
