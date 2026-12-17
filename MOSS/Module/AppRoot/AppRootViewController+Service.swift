//
//  AppRootViewController+Service.swift
//  MOSS
//

import MossClientNet
import MossNostrKit

extension AppRootViewController {
    func configDeviceService(keyPair: KeyPair?) {
        VersionService.shared.configDevice()
    }
}

extension AppRootViewController {

    func configService(old: KeyPair?, new: KeyPair?) {
        configChat(old: old, new: new)
        configMoments(old: old, new: new)
        configTeamService(old: old, new: new)
        configVersion(old: old, new: new)
        configFileUploadService(old: old, new: new)
    }

    private func configChat(old: KeyPair?, new: KeyPair?) {
        ChatServiceInstance()?.configService(old: old, new: new)
    }

    private func configMoments(old: KeyPair?, new: KeyPair?) {
        MomentsServiceInstance?.configService(old: old, new: new)
    }

    /// Fetch team account messages
    private func configTeamService(old: KeyPair?, new: KeyPair?) {
        if let new {
            Task {
                let teamService = TeamService(keyPair: new)
                let entities = try? await teamService.updateTeamInfo()
                if let firstEntity = entities?.first {
                    try? teamService.insertIntoChat(teamEntity: firstEntity)
                }
            }
        }
    }

    private func configVersion(old: KeyPair?, new: KeyPair?) {
        VersionService.shared.configUser(old: old, new: new)
    }

    private func configFileUploadService(old: KeyPair?, new: KeyPair?) {
        Task {
            // On account switch, cancel the old upload tasks first, then reset the upload service configuration.
            await FileUploadService.shared.cancelAll()
            await FileUploadService.shared.clearConfig()

            if let new {
                await FileUploadService.shared.configure(
                    userKeyPair: new
                )
            }
        }
    }
}
