//
//  ExtensionSecureStore.swift
//  MOSS
//

import Foundation
import MossKitExtension

enum ExtensionSecureKey: String {
    case userPrivateKey = "user_private_key"
}

final class ExtensionSecureStore {
    private let store = KeychainStore(
        service: "com.moss.extension.secure-store",
        accessibility: .afterFirstUnlockThisDeviceOnly
    )

    func getString(for key: ExtensionSecureKey) -> String? {
        do {
            return try store.string(forKey: key.rawValue)
        } catch {
            ExtensionELog("Read \(key.rawValue) from Keychain failed: \(error)")
            return nil
        }
    }

    @discardableResult
    func setString(_ value: String?, for key: ExtensionSecureKey) -> Bool {
        do {
            if let value, !value.isEmpty {
                try store.set(value, forKey: key.rawValue)
            } else {
                try store.removeValue(forKey: key.rawValue)
            }
            return true
        } catch {
            ExtensionELog("Update \(key.rawValue) in Keychain failed: \(error)")
            return false
        }
    }
}
