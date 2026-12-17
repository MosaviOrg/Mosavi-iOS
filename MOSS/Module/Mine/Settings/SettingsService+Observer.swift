//
//  SettingsService+Observer.swift
//  MOSS
//

import MossClientCore
import MossClientNet

import Foundation
import MossKit

extension SettingsService {
    func addObserver() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(accountDidChanged),
            name: .UserAccountDidChangedNotification,
            object: nil
        )
    }

    @objc
    func accountDidChanged(_ notification: Notification) {
        guard let userInfo = notification.userInfo else { return }
        let newAccount = userInfo[UserDidChangedNewAccountKey] as? UserAccount

        guard newAccount != nil else {
            // User logged out; reset to defaults to avoid leftover config from the previous account
            channelPrivacySettings = ChannelPrivacySettings()
            return
        }
        triggerMyPreferencesSync()
    }

    func triggerMyPreferencesSync() {
        Task { [weak self] in
            await self?.syncSettingsFromMyPreferences()
        }
    }

    private func syncSettingsFromMyPreferences() async {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return
        }
        let apiService = MossApiService(keyPair: keyPair)
        do {
            let remoteSettings = try await apiService.getMyPreferences()
            var settings = channelPrivacySettings
            settings.inviteNeedApproval = remoteSettings.requireApproval
            channelPrivacySettings = settings
        } catch {
            MSLogger.error("SettingsService syncSettingsFromMyPreferences failed: \(error)")
        }
    }
}

extension SettingsService: AppStatusListenerDelegate {
    func appDidBecomeActive() {
        triggerMyPreferencesSync()
    }

    func appWillResignActive() {
        triggerMyPreferencesSync()
    }
}
