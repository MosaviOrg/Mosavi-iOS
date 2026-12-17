//
//  VersionService+UpgradeAlert.swift
//  MOSS
//

import MossClientNet

import MossClientDB

extension VersionService {

    /// Checks for version updates
    func checkVersionUpgrade() {
        // Determine whether a version update check is needed
        // guard shouldCheckVersion else {
        //     return
        // }
        Task {
            do {
                let clientKey = try AppTool.getClientKey()
                let lang = SettingsServiceInstance.appLanguage
                let apiService = MossApiService(keyPair: clientKey)
                let data = try await apiService.getVersion(lang: lang)
                APPILog("checkVersionUpgrade data: \(String(describing: data))")
                if let data, data.version.count > 0 {
                    DispatchQueue.asyncMain {
                        self.upgradeHandler(data)
                    }
                } else {
                    // No update needed; reset the prompt count
                    resetVersionTimes()
                }
                // Update the last check time
                updateLastCheckTime()
            } catch {
                APPELog("checkVersionUpgrade error: \(error)")
            }
        }
    }

    private func upgradeHandler(_ data: VersionUpgradeData) {
        if data.forcedUpdate {
            /* If it is a forced update */
            // Show the update alert
            presentUpdateAlert(data)
        } else {
            /* If it is not a forced update */
            // Get the number of version prompts already shown on this device
            let noticeTimes = getVersionTimes()
            var times = noticeTimes[data.version] ?? 0
            // If the prompt count is below the maximum
            if times < data.noticeMaxTimes {
                // Show the update alert
                presentUpdateAlert(data)
            }
            // Update the prompt count
            times += 1
            setVersionTimes(version: data.version, times: times)
        }
    }

    /// Show the update alert
    private func presentUpdateAlert(_ data: VersionUpgradeData) {
        VersionUpgradeAlert.showSingleAlert(
            title: data.noticeTitle,
            message: data.noticeContent,
            // A forced update does not show the cancel button
            showCancel: data.forcedUpdate == false,
            showConfirm: true,
            confirmAction: {
                if data.forcedUpdate {
                    // Forced update handling
                    self.prepareForcedUpgrade()
                }
                // Open the App Store
                AppTool.gotoAppStore(url: data.iosURL)
            }
        )
    }

    /// Handling before jumping to the App Store on a forced update
    /// 1. Log out
    /// 2. Delete all user databases
    private func prepareForcedUpgrade() {
        /* Log out locally right away without waiting for the Push Token deletion */
        AccountServiceInstance()?.forceLogout(postNotification: true)
        /* Delete all user databases */
        UserDatabaseHelper.deleteAllUserDatabases()
    }

    private var shouldCheckVersion: Bool {
        let frequency = 1 * 60 * 60  // 1 hour
        let now = Date().currentTimestamp
        if let lastCheckTime, now - lastCheckTime < frequency {
            return false
        }
        return true
    }

    private func updateLastCheckTime() {
        lastCheckTime = Date().currentTimestamp
    }
}
