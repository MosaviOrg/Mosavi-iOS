//
//  SettingsViewController+Action.swift
//  MOSS
//

import MossClientUI
import Foundation

extension SettingsViewController {
    func didSelectCell(type: SettingsCellType) {
        switch type {
        case .account:
            let settingsAccountVC = SettingsAccountViewController()
            navigationController?.pushViewController(settingsAccountVC, animated: true)
        case .notification:
            let notificationVC = SettingsNotificationViewController()
            navigationController?.pushViewController(notificationVC, animated: true)
        case .general:
            let generalVC = SettingsGeneralViewController()
            navigationController?.pushViewController(generalVC, animated: true)
        case .privacy:
            let privacyVC = SettingsPrivacyViewController()
            navigationController?.pushViewController(privacyVC, animated: true)
        case .relayManagement:
            let relayVC = SettingsRelayViewController()
            navigationController?.pushViewController(relayVC, animated: true)
        case .about:
            let aboutVC = SettingsAboutViewController()
            navigationController?.pushViewController(aboutVC, animated: true)
        case .logout:
            showLogoutSheet()
        case .switchAccount:
            switchAccount()
        default:
            break
        }
    }

    private func showLogoutSheet() {
        if ChatCallServiceInstance.checkInCalling() == true {
            return
        }
        var config = MSSheetConfiguration.default()
        config.messageText = "sign_out_popup_desc".localized
        config.redButtonText = "settings_account_sign_out".localized
        config.redButtonAction = { [weak self] in
            Task { @MainActor [weak self] in
                guard let self else { return }
                beginLoading()
                defer { endLoading() }
                do {
                    try await AccountServiceInstance()?.logout(postNotification: true)
                } catch {
                    AccountELog("AccountService logout failed: \(error)")
                    error.showApiErrorToast(from: self)
                }
            }
        }
        MSSheet.showSheet(config: config)
    }

    private func switchAccount() {
        if ChatCallServiceInstance.checkInCalling() == true {
            return
        }
        guard let switchAccountVC = AccountServiceInstance()?.buildAccountManagerVC() else {
            return
        }
        navigationController?.pushViewController(switchAccountVC, animated: true)
    }
}
