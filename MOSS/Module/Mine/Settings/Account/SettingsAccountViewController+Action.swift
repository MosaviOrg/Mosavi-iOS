//
//  SettingsAccountViewController+Action.swift
//  MOSS
//

import MossClientUI
import MossClientNet

extension SettingsAccountViewController {
    func showDeleteAccountSheet() {
        if ChatCallServiceInstance.checkInCalling() == true {
            return
        }
        var config = MSSheetConfiguration.default()
        config.messageText = "delete_account_desc".localized
        config.redButtonText = "delete_account_popup_title".localized
        config.redButtonAction = { [weak self] in
            guard let self else { return }
            self.deleteAccount()
        }
        MSSheet.showSheet(config: config)
    }

    func deleteAccount() {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return
        }

        Task { @MainActor in
            let loadingView = MSAlert.loadingToast(from: self)
            loadingView.presentAlert()

            let apiService = MossApiService(keyPair: keyPair)
            do {
                try await PushService.deleteTokens(keyPair: keyPair)
                try await apiService.terminate()
                AccountILog("Delete account terminate success")
                loadingView.dismissAlert()
                AccountServiceInstance()?.deletedAccount()
            } catch {
                AccountELog("Delete account terminate failed error: \(error)")
                PushService.upsertTokens(keyPair: keyPair)
                loadingView.dismissAlert()
                handleDeleteFailed(error: error)
            }
        }
    }

    func handleDeleteFailed(error: Error) {
        MSAlert.showSingleAlert(title: "delete_account_failed_retry_later_toast".localized)
    }
}
