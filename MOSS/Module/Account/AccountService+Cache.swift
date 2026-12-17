//
//  AccountService+Cache.swift
//  MOSS
//

import MossKit
import MossNostrKit

extension AccountService {

    /// After uninstall and reinstall, the local cache is cleared but the Keychain may remain, so account credentials are cleaned up on first launch.
    func clearStaleAccountKeychainOnFreshInstall() {
        guard KeyValueCache.shared.containsKey(ACCOUNT_METADATA_CACHE_NAME) == false else {
            return
        }
        AccountKeychainStore.shared.removeAll()
    }

    /// Reads the nsec of the current logged-in user
    var loginUserNsecCache: String? {
        return AccountKeychainStore.shared.currentLoginNsec()
    }

    /// Restores the current logged-in user from the multi-account list
    var loginUserAccountCache: UserAccount? {
        // Account storage is keyed by pubkey; the current UserAccount is no longer serialized separately
        guard let loginNsec,
              let loginKeyPair = KeyPair(nsec: loginNsec)
        else {
            return nil
        }
        return AccountManager.shared.getAccountList().first(where: {
            $0.keyPair?.publicKeyHex == loginKeyPair.publicKeyHex
        })
    }

    /// Updates the login credential cache based on the current `loginNsec`
    func updateLoginUserNsecCache() {
        AccountKeychainStore.shared.setCurrentLoginNsec(loginNsec)
    }
}
