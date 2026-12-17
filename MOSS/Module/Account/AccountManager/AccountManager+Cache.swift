//
//  AccountManager+Cache.swift
//  MOSS
//

import MossKit
import MossNostrKit

/// Cache of public Metadata keyed by account pubkey
let ACCOUNT_METADATA_CACHE_NAME = "account_metadata_cache_name"

/// Whether the account management page should show the update tip
private let ACCOUNT_NEED_SHOW_UPDATE_TIP = "account_need_show_update_tip"

private typealias AccountMetadataCache = [String: UserMetadata]

private enum AccountCacheError: Error {
    case invalidPrivateKey
}

extension AccountManager {

    /// Whether the account management page should show the update tip; defaults to false
    func needShowAccountUpdateTip() -> Bool {
        return KeyValueCache.shared.bool(forKey: ACCOUNT_NEED_SHOW_UPDATE_TIP)
    }

    /// Sets whether the account management page should show the update tip
    /// - Parameter needShow: Whether it should be shown
    /// - Added in 1.8.0: set to true after a forced logout following an app version update
    /// - Set to false after a successful login/sign-up
    func setNeedShowAccountUpdateTip(_ needShow: Bool) {
        KeyValueCache.shared.setBool(needShow, forKey: ACCOUNT_NEED_SHOW_UPDATE_TIP)
    }

    /// Reads the account list in storage order; the most recently logged-in account is last
    func _getAccountList() -> [UserAccount] {
        do {
            // An empty array is also valid storage
            if let accountList = try accountListFromCurrentStorage() {
                return accountList
            }
        } catch {
            AccountELog("AccountManager read current account storage Error: \(error)")
        }
        return []
    }

    /// Writes the complete account list to the new storage
    func saveAccountList(accountList: [UserAccount]) throws {
        var privateKeyHexList: [String] = []
        var metadataCache: AccountMetadataCache = [:]

        for account in accountList {
            guard let keyPair = account.keyPair else {
                throw AccountCacheError.invalidPrivateKey
            }
            let pubkey = keyPair.publicKeyHex
            privateKeyHexList.append(keyPair.privateKeyHex)
            if var metadata = account.metadata {
                // Metadata is always keyed by the pubkey derived from the private key
                metadata.pubkey = pubkey
                metadataCache[pubkey] = metadata
            }
        }

        let metadataData = try JSONEncoder().encode(metadataCache)
        // Metadata can be rebuilt, so write it first and commit last with the Keychain private key list
        KeyValueCache.shared.setObject(metadataData, forKey: ACCOUNT_METADATA_CACHE_NAME)
        try AccountKeychainStore.shared.setAccountPrivateKeyHexList(privateKeyHexList)
        NotificationCenter.default.post(name: .AccountListDidUpdate, object: nil)
    }

    /// Reads from the new storage and assembles the complete account list
    func accountListFromCurrentStorage() throws -> [UserAccount]? {
        // The Keychain private key list is the sole authoritative data for account recovery
        guard let privateKeyHexList = try AccountKeychainStore.shared.accountPrivateKeyHexList() else {
            return nil
        }
        let metadataCache: AccountMetadataCache
        do {
            metadataCache = try accountMetadataCache() ?? [:]
        } catch {
            // Metadata is public and rebuildable; a decoding failure does not block account recovery
            AccountELog("AccountManager decode metadata cache Error: \(error)")
            metadataCache = [:]
        }
        // The order of the private key array is the account storage order
        return try privateKeyHexList.map { privateKeyHex in
            guard let keyPair = KeyPair(privateKeyHex: privateKeyHex) else {
                throw AccountCacheError.invalidPrivateKey
            }
            return UserAccount(
                keyPair: keyPair,
                metadata: metadataCache[keyPair.publicKeyHex]
            )
        }
    }

    /// Reads the new Metadata cache keyed by pubkey
    private func accountMetadataCache() throws -> AccountMetadataCache? {
        guard let data = KeyValueCache.shared.data(forKey: ACCOUNT_METADATA_CACHE_NAME) else {
            return nil
        }
        return try JSONDecoder().decode(AccountMetadataCache.self, from: data)
    }

}
