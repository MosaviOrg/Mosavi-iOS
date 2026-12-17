//
//  AccountService.swift
//  MOSS
//

import Foundation
import MossClientCore
import MossKit
import MossNostrKit

func AccountILog(_ message: String) {
    MSLogger.info("👤👤👤 \(message)", category: .account)
}

func AccountELog(_ message: String) {
    MSLogger.error("👤👤👤 \(message)", category: .account)
}

var accountService: AccountService? {
    return AccountServiceInstance() as? AccountService
}

/// A singleton service
class AccountService: MSService {

    private(set) var loginNsec: String?
    private(set) var loginUserAccount: UserAccount?
    var relayUserMetadataDidUpdateObserver: NSObjectProtocol?

    /// Initializes the account service and restores the login state
    required init() {
        super.init()
        // OPEN_SOURCE: The open-source build does not include the legacy VersionService cache migration; delete the next line.
        VersionService.shared.configAccountStorage()
        clearStaleAccountKeychainOnFreshInstall()
        loginNsec = loginUserNsecCache
        loginUserAccount = loginUserAccountCache
        normalizeLoginCacheState()
        appendLoginUserAccount()
    }

    deinit {
        if let relayUserMetadataDidUpdateObserver {
            NotificationCenter.default.removeObserver(relayUserMetadataDidUpdateObserver)
        }
    }

    // MARK: - Login / Logout / Signup

    /// - After a successful login, a ``UserAccount`` is generated
    /// - Important: Call this to save Account data locally and post the account switch notification
    func finishLogin(with userAccount: UserAccount) {
        _login(with: userAccount)
        postAccountDidChangedNotification(old: nil, new: loginUserAccount)
    }

    /// After a successful sign-up, ``AccountSignUpViewModel`` generates a ``UserAccount``
    /// - Important: Call this to save Account data locally without posting the account switch notification
    func signup(with userAccount: UserAccount) {
        _login(with: userAccount)
    }

    /// After sign-up the app does not enter the home page immediately; this runs once the sign-up flow ends
    /// - Important: Call this to only post the account switch notification
    func finishSignUp(with userAccount: UserAccount) {
        postAccountDidChangedNotification(old: nil, new: loginUserAccount)
    }

    /// Logs out the account
    /// - Parameter postNotification: Whether to post the account change notification; defaults to true
    func _logout(postNotification: Bool = true) {
        AccountILog("AccountService logout, isLogin: \(isLogin), postNotification: \(postNotification)")
        guard isLogin else {
            return
        }
        let oldUserAccount = loginUserAccount
        loginNsec = nil
        loginUserAccount = nil
        updateLoginUserNsecCache()
        if postNotification {
            postAccountDidChangedNotification(old: oldUserAccount, new: nil)
        }
    }

    func _updateUserMetadata(metadata: UserMetadata) {
        AccountILog("AccountService updateUserMetadata, isLogin: \(isLogin)")
        guard isLogin else {
            return
        }
        // update metadata
        loginUserAccount?.updataMetadata(metadata: metadata)
        if let loginUserAccount {
            AccountManager.shared.updateAccount(with: loginUserAccount)
        }
        NotificationCenter.default.post(name: .UserMetadataDidChangedNotification, object: loginUserAccount)
    }

    // MARK: - Switch Account

    /// Before switching accounts and fetching the new account's data, post a notification so AppRoot can destroy instances bound to the old key
    /// Otherwise crashes may occur
    /// 1. AppRoot destroys the current account's live Gateway/Relay environment
    /// 2. HistoryEventTaskManager creates an independent database and history event handler environment for the new account
    func postBeforeSwitchAccountNotification() {
        AccountILog("AccountService post UserAccountBeforeSwitchNotification")
        guard let old = AccountServiceInstance()?.userAccount else {
            return
        }
        var userInfo: [AnyHashable: Any] = [:]
        userInfo.updateValue(old, forKey: UserDidChangedOldAccountKey)
        NotificationCenter.default.post(name: .UserAccountBeforeSwitchNotification, object: self, userInfo: userInfo)
    }

    /// Switches account by signing up a given account
    /// - Important: Does not post the account switch notification
    @MainActor
    func switchAccountSignup(oldUserAccount: UserAccount, userAccount: UserAccount) async throws {
        try await deletePushTokens(for: oldUserAccount)
        _switchAccount(to: userAccount)
    }

    /// Switches account by logging in to a given account
    /// - Important: Call this to post the account switch notification
    @MainActor
    func switchAccountLogin(oldUserAccount: UserAccount, userAccount: UserAccount) async throws {
        try await deletePushTokens(for: oldUserAccount)
        _switchAccount(to: userAccount)
        postAccountDidChangedNotification(old: oldUserAccount, new: userAccount)
    }

    /// Switches account by signing up a given account and entering the KeyPair info page; calling this enters the MainTab page
    /// - Important: Call this to only post the account switch notification
    func finishSwitchAccountSignup(oldUserAccount: UserAccount, userAccount: UserAccount) {
        AccountILog("AccountService finishSwitchAccountSignup")
        postAccountDidChangedNotification(old: oldUserAccount, new: userAccount)
    }

    // MARK: - Private

    private func _login(with userAccount: UserAccount) {
        let pubkey = userAccount.keyPair?.publicKeyHex ?? ""
        AccountILog("AccountService login, isLogin: \(isLogin), to user: \(pubkey)")
        if isLogin {
            return
        }
        performLogin(with: userAccount)
    }

    /// Switch account
    private func _switchAccount(to userAccount: UserAccount) {
        let pubkey = userAccount.keyPair?.publicKeyHex ?? ""
        AccountILog("AccountService switchAccount, isLogin: \(isLogin), to user: \(pubkey)")
        performLogin(with: userAccount)
    }

    @MainActor
    private func deletePushTokens(for userAccount: UserAccount) async throws {
        guard let keyPair = userAccount.keyPair else {
            throw LoginError.invalidKey
        }
        try await PushService.deleteTokens(keyPair: keyPair)
    }

    /// Updates the current logged-in account and writes it to the account list
    private func performLogin(with userAccount: UserAccount) {
        loginNsec = userAccount.keyPair?.nsec
        loginUserAccount = userAccount
        updateLoginUserNsecCache()
        appendLoginUserAccount()
        // Clear the UpdateTip flag after a successful login
        AccountManager.shared.setNeedShowAccountUpdateTip(false)
    }

    /// Verifies at launch that the nsec matches the restored account
    private func normalizeLoginCacheState() {
        guard let loginNsec else { return }
        if loginUserAccount?.keyPair?.nsec == loginNsec {
            return
        }
        // Clean up the fake login state when no account matches the nsec
        AccountELog("AccountService detect inconsistent login cache, clear login state")
        self.loginNsec = nil
        self.loginUserAccount = nil
        updateLoginUserNsecCache()
    }

    /// Records the current logged-in account as the most recently logged-in account
    private func appendLoginUserAccount() {
        if let loginUserAccount {
            AccountManager.shared.appendAccount(account: loginUserAccount)
        }
    }

    /// Posts the account switch notification
    private func postAccountDidChangedNotification(old: UserAccount?, new: UserAccount?) {
        var userInfo: [AnyHashable: Any] = [:]
        if let old = old {
            userInfo.updateValue(old, forKey: UserDidChangedOldAccountKey)
        }
        if let new = new {
            userInfo.updateValue(new, forKey: UserDidChangedNewAccountKey)
        }
        NotificationCenter.default.post(name: .UserAccountDidChangedNotification, object: self, userInfo: userInfo)
    }
}
