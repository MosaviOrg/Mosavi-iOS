//
//  AccountServiceProtocol.swift
//  MOSS
//

import Foundation
import MossKit
import MossNostrKit

extension Notification.Name {
    /// Posted after the account changes (login, registration, logout, etc.)
    /// - Object is AccountManager
    /// - UserInfo contains UserDidChangedOldAccountKey and UserDidChangedNewAccountKey
    static let UserAccountDidChangedNotification = Notification.Name("user_account_did_changed")

    /// Posted after user info is updated
    /// - Object is current UserAccount
    static let UserMetadataDidChangedNotification = Notification.Name("user_metadata_did_changed")

    /// Posted before switching accounts, used to destroy old key-bound instances when switching
    /// - Object is AccountManager
    /// - UserInfo contains UserDidChangedOldAccountKey
    static let UserAccountBeforeSwitchNotification = Notification.Name("user_account_before_switch")

    /// Posted after an account is removed in the account management page
    /// - Object is account pubkeyHex which is removed
    static let UserAccountDidRemove = Notification.Name("user_account_did_remove")
}

let UserDidChangedOldAccountKey = "user_did_changed_old_account_key"
let UserDidChangedNewAccountKey = "user_did_changed_new_account_key"

/// Service Protocol of account business
protocol AccountServiceProtocol: MSServiceProtocol {

    /// Account info of the currently logged-in user
    var userAccount: UserAccount? { get }

    /// Key pair of the currently logged-in user
    var keyPair: KeyPair? { get }

    var loginPubkey: String? { get }

    var isLogin: Bool { get }

    /// All users in account management
    var accountList: [UserAccount] { get }

    /// Updates user info
    func updateUserMetadata(metadata: UserMetadata)

    /// Logs out; after the Push Token is deleted successfully, resets loginUserAccount and returns to the StartUp page
    /// - Parameter postNotification: Whether to post the logout notification; usually true
    @MainActor
    func logout(postNotification: Bool) async throws

    /// Force logout; clears local login state immediately and deletes the Push Token asynchronously
    /// - Parameter postNotification: Whether to post the logout notification
    func forceLogout(postNotification: Bool)

    /// Called on account deletion; logs out and removes the account from the list
    func deletedAccount()

    /// Opens the login page
    func presentLoginVC()

    /// Opens the registration page
    func presentSignUpVC()

    /// Builds and returns the account management view controller
    func buildAccountManagerVC() -> UIViewController

    /// Marks that the account management page should show the new version update hint
    func markAccountManagerNeedShowUpdateTip()
}

func AccountServiceInstance() -> AccountServiceProtocol? {
    return ServiceCenter.shared.getServiceInstance(AccountServiceProtocol.self)
}
