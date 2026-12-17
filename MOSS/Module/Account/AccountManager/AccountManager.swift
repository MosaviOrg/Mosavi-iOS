//
//  AccountManager.swift
//  MOSS
//

import MossClientDB
import MossNostrKit

extension Notification.Name {
    /// ``AccountManager`` account list did change notification
    static let AccountListDidUpdate = Notification.Name("AccountListDidUpdate")
}

/// Multi-account management
class AccountManager {
    static let shared = AccountManager()

    /// Reads the account list; the most recently logged-in account comes first
    func getAccountList() -> [UserAccount] {
        return _getAccountList().reversed()
    }

    /// Records the account as the most recently logged-in account
    func appendAccount(account: UserAccount) {
        var accountList = _getAccountList()
        // Remove the old record and append to the end, keeping the recent-login order
        accountList.removeAll { $0.keyPair?.publicKeyHex == account.keyPair?.publicKeyHex }
        accountList.append(account)
        do {
            try saveAccountList(accountList: accountList)
        } catch {
            AccountELog("AccountManager appendAccount Error: \(error)")
        }
    }

    /// Deletes the given account from the account list
    func removeAccount(pubkey: String) {
        var accountList = _getAccountList()
        accountList.removeAll { $0.keyPair?.publicKeyHex == pubkey }
        do {
            try saveAccountList(accountList: accountList)
            // After the new storage is written successfully, post the notification and delete the account database
            NotificationCenter.default.post(name: .UserAccountDidRemove, object: pubkey, userInfo: nil)
            UserDatabaseHelper.deleteUserDatabase(pubkey: pubkey)
        } catch {
            AccountELog("AccountManager removeAccount Error: \(error)")
        }
    }

    /// Updates the profile of the account with the same pubkey in the account list
    func updateAccount(with account: UserAccount) {
        let accountList = _getAccountList()
        let newList = accountList.map { (oldAccount) -> UserAccount in
            if oldAccount.keyPair?.publicKeyHex == account.keyPair?.publicKeyHex {
                return account
            } else {
                return oldAccount
            }
        }
        do {
            try saveAccountList(accountList: newList)
        } catch {
            AccountELog("AccountManager updateAccount Error: \(error)")
        }
    }
}

// MARK: - actions
extension AccountManager {

    func beforeSwitchAccount() {
        AccountILog("AccountManager beforeSwitchAccount")
        accountService?.postBeforeSwitchAccountNotification()
    }

    /// Login failed; reconfigure login data
    /// 1. Connect to the database
    /// 2. Reconfigure RelayClient
    /// 3. Re-register RelayEventHandlerManager
    /// 4. Reconfigure RelayPool
    /// 5. Re-subscribe to relays
    /// 6. Restart awakentask to fetch events from during the account switch
    func failedSwitchAccount() {
        AccountILog("failedSwitchAccount reconfig login user data")
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            AccountELog("failedSwitchAccount keyPair is nil")
            return
        }
        guard let rootVC = UIApplication.rootVC() as? AppRootViewController,
            rootVC.mainTabBarVC != nil
        else {
            AccountELog("failedSwitchAccount rootVC or mainTabBarVC is nil")
            return
        }
        rootVC.configLoginUserData(new: keyPair)
    }

    func markNeedShowUpdateTip() {
        setNeedShowAccountUpdateTip(true)
    }
}
