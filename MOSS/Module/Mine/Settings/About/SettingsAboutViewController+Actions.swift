//
//  SettingsAboutViewController+Actions.swift
//  MOSS
//

import MossClientUI
import MossClientNet

extension SettingsAboutViewController {
    func didSelectCell(type: SettingsAboutCellType, indexRow: Int) {
        switch type {
        case .version:
            if hasNewVersion {
                // A new version is available
                gotoAppStore()
            } else {
                // No new version
                showToast()
            }
        }
    }

    internal func checkVersionUpgrade() {
        Task {
            do {
                let clientKey = try AppTool.getClientKey()
                let lang = SettingsServiceInstance.appLanguage
                let apiService = MossApiService(keyPair: clientKey)
                let data = try await apiService.getVersion(lang: lang)
                if let data, data.version.count > 0 {
                    // A new version is available
                    setHasNewVersion(true)
                } else {
                    // No new version
                    setHasNewVersion(false)
                }
            } catch {

            }
        }
    }

    internal func setHasNewVersion(_ hasNewVersion: Bool) {
        DispatchQueue.asyncMain {
            self.hasNewVersion = hasNewVersion
            self.tableView.reloadData()
        }
    }

    private func gotoAppStore() {
        AppTool.gotoAppStore()
    }

    private func showToast() {
        MSAlert.showToast(title: "settings_about_v_update_latest_toast".localized, imageName: "toast_success")
    }
}
