//
//  ChannelService+Manage.swift
//  MOSS
//

import MossClientDB
import Foundation

extension ChannelService {
    /// Update the channel public search switch
    func updateChannelPublicSearch(channelId: String, enabled: Bool) async throws {
        guard ChannelMetadataOpr.shared.find(id: channelId) != nil else {
            throw ChannelServiceError.channelNotFound
        }
        let params = ChannelUpdateRequestParams(publicSearchEnabled: enabled)
        let response = try await apiService.updateChannel(channelId: channelId, params: params)
        _ = try dbCoordinator.upsertChannelDataAndChat(response)
    }

    /// Update the channel mute-all switch
    func updateChannelAllMuted(channelId: String, enabled: Bool) async throws {
        guard ChannelMetadataOpr.shared.find(id: channelId) != nil else {
            throw ChannelServiceError.channelNotFound
        }
        let params = ChannelUpdateRequestParams(allMuted: enabled)
        let response = try await apiService.updateChannel(channelId: channelId, params: params)
        _ = try dbCoordinator.upsertChannelDataAndChat(response)
    }

    /// Dissolve channel
    func disbandChannel(channelId: String) async throws {
        guard ChannelMetadataOpr.shared.find(id: channelId) != nil else {
            throw ChannelServiceError.channelNotFound
        }
        let response = try await apiService.disbandChannel(channelId: channelId)
        try dbCoordinator.handleMetadataAction(response.metadata)
    }

    /// Initiate channel owner transfer
    func changeChannelOwner(channelId: String, targetPubkey: String) async throws {
        guard ChannelMetadataOpr.shared.find(id: channelId) != nil else {
            throw ChannelServiceError.channelNotFound
        }
        let params = ChannelTransferOwnerRequestParams(targetPubkey: targetPubkey)
        let response = try await apiService.transferChannelOwner(channelId: channelId, params: params)
        await MainActor.run {
            dbCoordinator.handleTransferOwner(response)
        }
    }

    /// Handle channel owner transfer
    @discardableResult
    func changeChannelOwnerAction(
        channelId: String,
        applyId: String,
        action: ChannelTransferOwnerActionRequestParams.Action
    ) async throws -> ChannelTransferOwnerResponseData {
        guard ChannelMetadataOpr.shared.find(id: channelId) != nil else {
            throw ChannelServiceError.channelNotFound
        }
        let params = ChannelTransferOwnerActionRequestParams(action: action)
        let response = try await apiService.transferChannelOwnerAction(
            channelId: channelId,
            applyId: applyId,
            params: params
        )
        await MainActor.run {
            dbCoordinator.handleTransferOwner(response)
        }
        return response
    }
}
