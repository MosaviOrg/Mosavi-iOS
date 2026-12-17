//
//  AccountKeychainStore.swift
//  MOSS
//

import Foundation
import MossKit

final class AccountKeychainStore {
    static let shared = AccountKeychainStore()

    private let currentLoginNsecAccount = "current-login-nsec"
    private let accountPrivateKeyHexListAccount = "account-private-key-hex-list"
    private let store = KeychainStore(
        service: "com.moss.account.secure-store",
        accessibility: .afterFirstUnlockThisDeviceOnly
    )

    private init() {}

    /// Reads the nsec of the current logged-in account
    func currentLoginNsec() -> String? {
        do {
            return try store.string(forKey: currentLoginNsecAccount)
        } catch {
            AccountELog("Read current login nsec from Keychain failed: \(error)")
            return nil
        }
    }

    /// Updates the nsec of the current logged-in account; passing `nil` deletes it
    @discardableResult
    func setCurrentLoginNsec(_ nsec: String?) -> Bool {
        do {
            if let nsec {
                try store.set(nsec, forKey: currentLoginNsecAccount)
            } else {
                try store.removeValue(forKey: currentLoginNsecAccount)
            }
            return true
        } catch {
            AccountELog("Update current login nsec in Keychain failed: \(error)")
            return false
        }
    }

    /// Reads the private key array saved in account storage order
    func accountPrivateKeyHexList() throws -> [String]? {
        guard let data = try store.data(forKey: accountPrivateKeyHexListAccount) else {
            return nil
        }
        return try JSONDecoder().decode([String].self, from: data)
    }

    /// Overwrites the private key array in the Keychain in account storage order
    func setAccountPrivateKeyHexList(_ privateKeyHexList: [String]) throws {
        let data = try JSONEncoder().encode(privateKeyHexList)
        try store.set(data, forKey: accountPrivateKeyHexListAccount)
    }

    /// Clears all credentials the Account module stores in the Keychain
    func removeAll() {
        do {
            try store.removeAll()
        } catch {
            AccountELog("Clear Account Keychain failed: \(error)")
        }
    }

}
