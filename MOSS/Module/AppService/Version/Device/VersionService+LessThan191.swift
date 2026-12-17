//
//  VersionService+LessThan191.swift
//  MOSS
//

import MossKit
import MossNostrKit

private let LEGACY_ACCOUNT_LIST_CACHE_NAME = "account_list_cache_name"
private let LEGACY_CURRENT_LOGIN_NSEC_KEY = "curr_login_nsec_key"

private enum AccountStorageMigrationError: Error {
    case invalidPrivateKey
}

/// Only used to decode account caches saved before 1.9.1
private struct LegacyAccountCache: Decodable {
    private let privateKeyHex: String
    private let metadata: UserMetadata

    private enum CodingKeys: String, CodingKey {
        case privateKeyHex = "privateKey"
        case metadata
    }

    var userAccount: UserAccount? {
        guard let keyPair = KeyPair(privateKeyHex: privateKeyHex) else {
            return nil
        }
        return UserAccount(keyPair: keyPair, metadata: metadata)
    }
}

extension VersionService {

    /// Migrates the legacy account cache to the current storage
    func configAccountStorage() {
        // Try to migrate synchronously before AccountService reads the login state
        migrateLegacyAccountListIfNeeded()
        migrateLegacyLoginNsecIfNeeded()
    }

    /// When the new storage does not exist, writes the whole legacy account cache into it
    private func migrateLegacyAccountListIfNeeded() {
        do {
            // An empty array also means the new storage is established and must not be overwritten by stale legacy data
            if try AccountManager.shared.accountListFromCurrentStorage() != nil {
                KeyValueCache.shared.setObject(nil, forKey: LEGACY_ACCOUNT_LIST_CACHE_NAME)
                return
            }
            guard let legacyAccountList = try legacyAccountList() else {
                return
            }
            try AccountManager.shared.saveAccountList(accountList: legacyAccountList)
            KeyValueCache.shared.setObject(nil, forKey: LEGACY_ACCOUNT_LIST_CACHE_NAME)
            APPILog("VersionService account storage migration for 1.9.1 succeeded")
        } catch {
            APPELog("VersionService account storage migration for 1.9.1 failed: \(error)")
        }
    }

    /// Decodes the account list saved before 1.9.1
    private func legacyAccountList() throws -> [UserAccount]? {
        guard let data = KeyValueCache.shared.data(forKey: LEGACY_ACCOUNT_LIST_CACHE_NAME) else {
            return nil
        }
        return try JSONDecoder().decode([LegacyAccountCache].self, from: data).map { accountCache in
            guard let userAccount = accountCache.userAccount else {
                throw AccountStorageMigrationError.invalidPrivateKey
            }
            return userAccount
        }
    }

    /// Migrates the legacy login nsec to the Keychain
    private func migrateLegacyLoginNsecIfNeeded() {
        guard let legacyNsec = KeyValueCache.shared.string(forKey: LEGACY_CURRENT_LOGIN_NSEC_KEY) else {
            return
        }
        if AccountKeychainStore.shared.currentLoginNsec() != nil {
            KeyValueCache.shared.setObject(nil, forKey: LEGACY_CURRENT_LOGIN_NSEC_KEY)
            return
        }
        guard AccountKeychainStore.shared.setCurrentLoginNsec(legacyNsec) else {
            return
        }
        KeyValueCache.shared.setObject(nil, forKey: LEGACY_CURRENT_LOGIN_NSEC_KEY)
    }
}
