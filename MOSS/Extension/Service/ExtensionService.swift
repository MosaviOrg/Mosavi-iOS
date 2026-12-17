//
//  ExtensionService.swift
//  MOSS
//

import Foundation
import MossClientCore

let extensionService = ExtensionService.service

enum ExtensionDataKey: String {
    case appForeground = "app_foreground"
    case userPubkey = "user_pubkey"
    case userPrivateKey = "user_private_key"
    case appLanguage = "app_language"
    case showPreviewText = "show_preview_text"
    case chatData = "chat_data"
    case sharedExtensionConfig = "shared_extension_config"
    case sharedExtensionData = "shared_extension_data"
}

/// Handles data sync between the extensions and the main app
/// - Approach: regular shared data goes through the App Group; sensitive data goes through the shared Keychain
/// - 1. After login, generate ExtensionUser from the database tables ``ContactEntity`` and ``UserMetadataEntity``
/// - 2. On logout, clear the ExtensionUser info
class ExtensionService {

    fileprivate static let service = ExtensionService()
    private let secureStore = ExtensionSecureStore()
    private let secureStoreInitializedKey = "extension_secure_store_initialized"

    private init() {
        // The share extension reads this service before viewDidLoad, so log initialization must also use the host build mode.
        MSLogger.configureForCurrentBuild()
        clearStaleSecureDataOnFreshInstall()
    }

    // MARK: - App

    func forceSynchronize() {
        let userDefaults = UserDefaults(suiteName: GROUP_NAME)
        userDefaults?.synchronize()
    }

    func getExtensionData<T>(key: ExtensionDataKey) -> T? {
        let userDefaults = UserDefaults(suiteName: GROUP_NAME)
        return userDefaults?.value(forKey: key.rawValue) as? T
    }

    func setExtensionData(key: ExtensionDataKey, value: Any?) {
        let userDefaults = UserDefaults(suiteName: GROUP_NAME)
        userDefaults?.set(value, forKey: key.rawValue)
        userDefaults?.synchronize()
    }

    /// After uninstall and reinstall, the App Group cache is cleared but the Keychain may remain, so leftover private keys are cleaned up on first launch.
    private func clearStaleSecureDataOnFreshInstall() {
        guard let userDefaults = UserDefaults(suiteName: GROUP_NAME) else { return }
        guard userDefaults.bool(forKey: secureStoreInitializedKey) == false else { return }
        _ = secureStore.setString(nil, for: .userPrivateKey)
        userDefaults.set(true, forKey: secureStoreInitializedKey)
        userDefaults.synchronize()
        ExtensionILog("ExtensionService first launch detected, cleared stale private key")
    }

    var appForeground: Bool {
        get { getExtensionData(key: .appForeground) ?? false }
        set { setExtensionData(key: .appForeground, value: newValue) }
    }

    var userPubkey: String? {
        get { getExtensionData(key: .userPubkey) }
        set { setExtensionData(key: .userPubkey, value: newValue) }
    }

    var userPrivateKey: String? {
        get {
            if let key = secureStore.getString(for: .userPrivateKey) {
                return key
            }
            // Migrate legacy plaintext value from App Group UserDefaults to Keychain.
            if let legacyValue: String = getExtensionData(key: .userPrivateKey), !legacyValue.isEmpty {
                let didPersist = secureStore.setString(legacyValue, for: .userPrivateKey)
                if didPersist {
                    setExtensionData(key: .userPrivateKey, value: nil)
                } else {
                    ExtensionELog("Migrate userPrivateKey to keychain failed, keep legacy cache as fallback")
                }
                return legacyValue
            }
            return nil
        }
        set {
            if let newValue {
                let didPersist = secureStore.setString(newValue, for: .userPrivateKey)
                if didPersist {
                    // Ensure plaintext legacy value is always removed.
                    setExtensionData(key: .userPrivateKey, value: nil)
                } else {
                    ExtensionELog("Save userPrivateKey to keychain failed")
                }
            } else {
                _ = secureStore.setString(nil, for: .userPrivateKey)
                setExtensionData(key: .userPrivateKey, value: nil)
            }
        }
    }

    var appLanguage: String? {
        get { getExtensionData(key: .appLanguage) }
        set { setExtensionData(key: .appLanguage, value: newValue) }
    }

    // MARK: - Notification settings

    func enableShowPreviewText() -> Bool {
        guard let userDefaults = UserDefaults(suiteName: GROUP_NAME) else {
            return true
        }
        let key = ExtensionDataKey.showPreviewText.rawValue
        if userDefaults.object(forKey: key) != nil {
            return userDefaults.bool(forKey: key)
        } else {
            // Default enable
            return true
        }
    }

    func updateEnableShowPreviewText(enable: Bool) {
        guard let userDefaults = UserDefaults(suiteName: GROUP_NAME) else {
            return
        }
        let key = ExtensionDataKey.showPreviewText.rawValue
        userDefaults.set(enable, forKey: key)
        userDefaults.synchronize()
    }
}
