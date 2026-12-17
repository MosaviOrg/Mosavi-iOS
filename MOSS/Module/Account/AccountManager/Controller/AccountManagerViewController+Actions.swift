//
//  AccountManagerViewController+Actions.swift
//  MOSS
//

import MossClientUI
import MossKit
import MossNostrKit

// MARK: - Action
extension AccountManagerViewController {
    /// Manage button at the top right
    @objc func managerButtonAction() {
        actionMode = .manage
    }

    @objc func cancelButtonAction() {
        actionMode = .switchAccount
    }

    func didSelectCell(type: AccountManagerCellType, indexRow: Int) {
        switch type {
        case .account:
            switchAccount(index: indexRow)
        case .add:
            showAddSheet()
        default:
            break
        }
    }

    func showAddSheet() {
        if accounts.count < MAX_ACCOUNT_COUNT {
            actionsSheet()
        } else {
            tipsSheet()
        }
    }

    /// Popup button
    private func actionsSheet() {
        MSSheet.showSheetWithoutTitle(from: self) { sheet in
            // Login button
            sheet.addItemView(
                title: "multi_account_log_in".localized,
                dismissAnimated: false
            ) {
                AccountServiceInstance()?.presentLoginVC()
            }
            // Sign-up button
            sheet.addItemView(
                title: "multi_account_sign_up".localized,
                dismissAnimated: false
            ) {
                AccountServiceInstance()?.presentSignUpVC()
            }
            sheet.addSeparatorView()
            sheet.addCancelItemView()
        }
    }

    /// Alert dialog
    private func tipsSheet() {
        var config = MSSheetConfiguration.default()
        config.messageText = String(format: "multi_account_limit_reached_popup_content_ios".localized, String(MAX_ACCOUNT_COUNT))
        MSSheet.showSheet(config: config)
    }

    /// Switch account on the current page
    func switchAccount(index: Int) {
        let account = accounts[index]
        // If the tapped account is already logged in, do not switch
        if account.keyPair?.publicKeyHex == AccountServiceInstance()?.loginPubkey {
            return
        }

        setupViewModel(keyPair: account.keyPair)
        Task {
            await beginSwitch()
        }
    }
}

// MARK: - login model
extension AccountManagerViewController {
    private func setupViewModel(keyPair: KeyPair?) {
        loginViewModel = AccountLoginViewModel()
        loginViewModel?.inputText = keyPair?.nsec
        loginViewModel?.loadingStatusChangedBlock = { [weak self] status in
            DispatchQueue.asyncMain { [weak self] in
                guard let self else { return }
                switch status {
                case .initialize:
                    if let loadingView {
                        loadingView.status = status
                        return
                    }
                    loadingView = AccountLoginLoadingView()
                    loadingView?.status = status
                    if let navigationBar = self.navigationController?.view {
                        loadingView?.showInView(view: navigationBar)
                    } else {
                        loadingView?.showInView(view: view)
                    }
                case .userDataFinish, .contactFinish, .chatFinish, .failed:
                    loadingView?.status = status
                }
            }
        }
    }

    private func beginSwitch() async {
        guard let loginViewModel else {
            return
        }
        do {
            AccountManager.shared.beforeSwitchAccount()
            let userAccount = try await loginViewModel.finishLogin()
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    if isAppNotActive() {
                        AccountELog("Switch account failed: app is not active")
                        handleFailed(error: LoginError.appNotActive)
                        return
                    }
                    do {
                        try await switchSuccessAction(with: userAccount)
                        loadingView?.dismiss()
                        loadingView = nil
                        AccountILog("Switch account success: \(userAccount)")
                    } catch {
                        handleFailed(error: error)
                    }
                }
            }
        } catch {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                self?.handleFailed(error: error)
            }
        }
    }

    private func handleFailed(error: Error) {
        loadingView?.dismiss()
        loadingView = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            AccountELog("Switch account failed: \(error)")
            var errorText = "sign_in_failed_toast".localized
            if let loginError = error as? LoginError {
                errorText = loginError.alertDescription
            } else {
                errorText = error.localizedDescription
            }

            MSAlert.showErrorToast(title: errorText)
            self.switchFailedAction()
        }
    }

    private func isAppNotActive() -> Bool {
        let state = UIApplication.shared.applicationState
        return state != .active
    }

    private func switchSuccessAction(with userAccount: UserAccount) async throws {
        let service = AccountServiceInstance()
        if let currentUserAccount = service?.userAccount {
            // Switch to an existing account
            try await accountService?.switchAccountLogin(oldUserAccount: currentUserAccount, userAccount: userAccount)
        } else {
            // Otherwise it may be the switch-account method used by the welcome page
            accountService?.finishLogin(with: userAccount)
        }
    }

    private func switchFailedAction() {
        // Account switch failed; log in again
        AccountManager.shared.failedSwitchAccount()
    }
}
