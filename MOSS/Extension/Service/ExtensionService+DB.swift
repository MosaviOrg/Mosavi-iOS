//
//  ExtensionService+DB.swift
//  MOSS
//

import Foundation
import WCDBSwift

extension ExtensionSettingsEntityName {
    /// App Badge Count
    static var appBadgeCount = registerName("appBadgeCount")
}

extension ExtensionService {
    /// Opens the encrypted extension database for `pubkey`, deriving its key from the account
    /// private key in the shared Keychain. Does nothing if it is already open for `pubkey`.
    /// - Parameter recreateUnreadable: Whether a database the key cannot open may be rebuilt.
    ///   Only the app passes `true`; the notification service extension never deletes it.
    /// - Returns: How the database was opened, `.opened` if it already was, or `nil` if it is unavailable.
    @discardableResult
    func createDB(pubkey: String, recreateUnreadable: Bool) -> ExtensionDatabaseCipher.OpenOutcome? {
        if extensionDBHelper.pubkey == pubkey, extensionDBHelper.database != nil {
            return .opened
        }
        return extensionDBHelper.initialize(
            pubkey: pubkey,
            privateKey: userPrivateKey,
            recreateUnreadable: recreateUnreadable
        )
    }

    func clearDB(pubkey: String) {
        extensionDBHelper.clear()
    }

    func findGroupKey(pubkey: String) -> ExtensionGroupkey? {
        return ExtensionGroupkeyOpr.shared.find(pubkey: pubkey)
    }

    var appBadgeCount: Int {
        get {
            ExtensionSettingsEntityOpr.shared.findByName(name: .appBadgeCount) ?? 0
        }
        set {
            try? ExtensionSettingsEntityOpr.shared.upsert(name: .appBadgeCount, value: newValue)
        }
    }
}
