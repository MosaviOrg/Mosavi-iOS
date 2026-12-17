//
//  ChannelService+Join.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import Foundation
import UIKit
import MossKit

extension ChannelService {
    enum ChannelJoinMode {
        case `public`
        case anonymous
    }

    /// Join channel
    func joinChannel(
        id channelId: String,
        joinMode: ChannelJoinMode
    ) async throws {
        let safeChannelId = channelId.trimmed
        guard !safeChannelId.isEmpty else {
            throw ChannelServiceError.invalidInput
        }

        let params = ChannelJoinRequestParams(isHidden: joinMode == .anonymous)
        let response = try await apiService.joinChannel(channelId: safeChannelId, params: params)
        _ = try dbCoordinator.upsertChannelDataAndChat(response, activateChat: true)
    }
}

extension ChannelService {
    /// Channel join entry:
    /// 1. If a local conversation exists, go straight to the chat page
    /// 2. Otherwise fetch the channel info and go to the join page
    @MainActor
    func pushChannelApplyOrMessage(
        channelId: String,
        onSuccess: (() -> Void)? = nil,
        onFailure: (() -> Void)? = nil
    ) {
        let safeChannelId = channelId.trimmed
        guard safeChannelId.isEmpty == false else {
            return
        }

        if ChatOpr.shared.find(id: safeChannelId) != nil,
           ChannelMemberOpr.shared.findSelf(channelId: safeChannelId) != nil {
            let config = PushMessageConfiguration(chatId: safeChannelId)
            ChatServiceInstance()?.pushChatMessage(config: config)
            onSuccess?()
            return
        }

        let loadingView = (Self.topNavigationController?.topViewController ?? Responder.topViewController).map {
            MSAlert.loadingToast(from: $0)
        }
        Task { @MainActor in
            do {
                let response = try await apiService.getChannel(channelId: safeChannelId)
                let metadata = response.metadata
                let config = ChannelApplyViewController.Configuration(
                    channelId: metadata.channelId,
                    avatarURL: metadata.avatarURL,
                    name: metadata.name,
                    memberCount: metadata.memberCount,
                    introduction: metadata.description
                )
                loadingView?.dismissAlert()
                let applyVC = ChannelApplyViewController(config: config)
                if let onSuccess {
                    Self.topNavigationController?.pushViewController(
                        applyVC,
                        animated: true,
                        completion: onSuccess
                    )
                } else {
                    Self.topNavigationController?.pushViewController(applyVC, animated: true)
                }
            } catch {
                loadingView?.dismissAlert()
                error.showApiErrorToast()
                onFailure?()
            }
        }
    }
}
