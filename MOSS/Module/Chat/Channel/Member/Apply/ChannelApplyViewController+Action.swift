//
//  ChannelApplyViewController+Action.swift
//  MOSS
//

import MossClientUI
import Foundation

extension ChannelApplyViewController {
    @objc
    func selectPublicJoinMode() {
        joinMode = .public
    }

    @objc
    func selectAnonymousJoinMode() {
        joinMode = .anonymous
    }

    @objc
    func joinButtonAction() {
        requestJoinChannel()
    }

    private func requestJoinChannel() {
        beginLoading()

        Task { [weak self] in
            guard let self else { return }
            do {
                let serviceJoinMode: ChannelService.ChannelJoinMode
                switch self.joinMode {
                case .public:
                    serviceJoinMode = .public
                case .anonymous:
                    serviceJoinMode = .anonymous
                }

                try await channelService?.joinChannel(
                    id: self.config.channelId,
                    joinMode: serviceJoinMode
                )

                joinChannelSuccess()
            } catch {
                ChatELog("Channel apply error: \(error)")
                await MainActor.run { [weak self] in
                    self?.endLoading()
                    error.showApiErrorToast()
                }
            }
        }
    }

    func joinChannelSuccess() {
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.endLoading()
            self.navigationController?.popToRootViewController(animated: false)
            let config = PushMessageConfiguration(chatId: self.config.channelId)
            ChatServiceInstance()?.pushChatMessage(config: config)
        }
    }
}
