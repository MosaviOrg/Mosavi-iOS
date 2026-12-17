//
//  AccountLoginViewController+Action.swift
//  MOSS
//

import MossClientUI
import MossClientNet

extension AccountLoginViewController {

    @objc func nextButtonAction() {
        guard NetworkTool.isReachability(showToast: true) else {
            return
        }
        guard self.loginKeyState == .valid else { return }

        // Check whether the account being logged in is the one already logged in
        let currentNsec = currentUserAccount?.keyPair?.nsec
        let inputNsec = viewModel.inputText
        if currentNsec == inputNsec {
            sameAccountAlert()
            return
        }

        AccountILog("Login next")
        Task {
            await self.beginLogin()
        }
    }

    private func beginLogin() async {
        do {
            AccountManager.shared.beforeSwitchAccount()
            let userAccount = try await self.viewModel.finishLogin()
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    if isAppNotActive() {
                        AccountELog("Switch account failed: app is not active")
                        handleFailed(error: LoginError.appNotActive)
                        return
                    }
                    do {
                        try await loginSuccessAction(with: userAccount)
                        loadingView?.dismiss()
                        loadingView = nil
                        AccountILog("Login next success: \(userAccount)")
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
            AccountELog("Login next failed: \(error)")
            // "Some information could not be loaded due to network issues. Please check your network settings and restart the app later."
            var errorText = "sign_in_failed_toast".localized
            if let loginError = error as? LoginError {
                errorText = loginError.alertDescription
            } else {
                errorText = error.localizedDescription
            }
            AccountELog("Login failed error text: \(errorText)")
            // If the login key is valid, provide a feedback entry
            if let inputKeyPair = self.viewModel.inputKeyPair {
                MSAlert.showAlert(
                    title: "sign_in_failed_feedback_alert_title".localized,
                    message: errorText,
                    rightActionTitle: "sign_in_failed_feedback_alert_btn".localized,
                    rightHandler: {
                        SettingsServiceInstance.presentFeedback(keyPair: inputKeyPair)
                    }
                )
            } else {
                MSAlert.showErrorToast(title: errorText)
            }
            // Account switch failed
            self.loginFailedAction()
        }
    }

    private func loginSuccessAction(with userAccount: UserAccount) async throws {
        if let currentUserAccount {
            // Switch account
            try await accountService?.switchAccountLogin(oldUserAccount: currentUserAccount, userAccount: userAccount)
        } else {
            accountService?.finishLogin(with: userAccount)
        }
    }

    private func loginFailedAction() {
        // Login failed; log in again
        AccountManager.shared.failedSwitchAccount()
    }

    private func isAppNotActive() -> Bool {
        let state = UIApplication.shared.applicationState
        return state != .active
    }

    private func sameAccountAlert() {
        let userName = currentUserAccount?.metadata?.userName ?? ""
        MSAlert.showSingleAlert(
            title: "multi_account_relogin_title".localized,
            message: "multi_account_relogin_content".localized + " '\(userName)'"
        )
    }
}
