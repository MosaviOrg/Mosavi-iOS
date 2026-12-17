//
//  AccountService+Protocol.swift
//  MOSS
//

import MossNostrKit
import MossKit

extension AccountService: AccountServiceProtocol {

    var userAccount: UserAccount? {
        return loginUserAccount
    }

    var keyPair: KeyPair? {
        return loginUserAccount?.keyPair
    }

    var loginPubkey: String? {
        return keyPair?.publicKeyHex
    }

    var isLogin: Bool {
        return !isEmptyString(loginNsec)
    }

    var accountList: [UserAccount] {
        return AccountManager.shared.getAccountList()
    }

    func updateUserMetadata(metadata: UserMetadata) {
        _updateUserMetadata(metadata: metadata)
    }

    @MainActor
    func logout(postNotification: Bool) async throws {
        guard loginPubkey != nil, let keyPair else {
            throw LoginError.invalidKey
        }
        try await PushService.deleteTokens(keyPair: keyPair)
        _logout(postNotification: postNotification)
    }

    func forceLogout(postNotification: Bool) {
        if let keyPair {
            Task { @MainActor in
                do {
                    try await PushService.deleteTokens(keyPair: keyPair)
                } catch {
                    AccountELog("AccountService forceLogout deleteTokens failed: \(error)")
                }
            }
        }
        _logout(postNotification: postNotification)
    }

    func deletedAccount() {
        guard let loginPubkey else {
            return
        }
        // Delete the account and log out, and remove the account from AccountManager
        AccountManager.shared.removeAccount(pubkey: loginPubkey)
        _logout()
    }

    func presentLoginVC() {
        AccountILog("AccountService presentLoginVC")
        if let topNavVC = Responder.topNavigationController {
            let loginVC = AccountLoginViewController(with: AccountVCConfig(currentUserAccount: loginUserAccount))
            topNavVC.pushViewController(loginVC, animated: true)
        }
    }

    func presentSignUpVC() {
        AccountILog("AccountService presentSignUpVC")
        if let topNavVC = Responder.topNavigationController {
            let signUpVC = AccountSignUpViewController(with: AccountVCConfig(currentUserAccount: loginUserAccount))
            topNavVC.pushViewController(signUpVC, animated: true)
        }
    }

    func buildAccountManagerVC() -> UIViewController {
        return AccountManagerViewController()
    }

    func markAccountManagerNeedShowUpdateTip() {
        AccountManager.shared.markNeedShowUpdateTip()
    }

    func onServiceInit() {
        AccountILog("AccountService onServiceInit")
        observeRelayUserMetadataDidUpdate()
    }
}
