//
//  ChannelService+Blacklist.swift
//  MOSS
//

import MossClientDB

extension ChannelService {
    /// Add to channel blacklist
    func addBlacklist(
        channelId: String,
        pubkeys: [String]
    ) async throws -> ChannelAddBlacklistResponseData {
        guard ChannelMetadataOpr.shared.find(id: channelId) != nil else {
            throw ChannelServiceError.channelNotFound
        }
        guard !pubkeys.isEmpty else {
            return ChannelAddBlacklistResponseData(succeeded: [], failed: [])
        }

        let params = ChannelAddBlacklistRequestParams(pubkeys: pubkeys)
        let response = try await apiService.addChannelBlacklist(
            channelId: channelId,
            params: params
        )
        try dbCoordinator.applyBlacklistedMembers(
            channelId: channelId,
            pubkeys: response.succeeded
        )
        return response
    }

    /// Query channel blacklist
    func listBlacklist(
        channelId: String,
        params: ChannelBlacklistListRequestParams
    ) async throws -> ChannelBlacklistListResponseData {
        guard ChannelMetadataOpr.shared.find(id: channelId) != nil else {
            throw ChannelServiceError.channelNotFound
        }
        return try await apiService.listChannelBlacklist(
            channelId: channelId,
            params: params
        )
    }

    /// Remove from channel blacklist
    func removeBlacklist(
        channelId: String,
        pubkeys: [String]
    ) async throws {
        guard ChannelMetadataOpr.shared.find(id: channelId) != nil else {
            throw ChannelServiceError.channelNotFound
        }
        guard !pubkeys.isEmpty else {
            return
        }

        let params = ChannelRemoveBlacklistRequestParams(pubkeys: pubkeys)
        try await apiService.removeChannelBlacklist(
            channelId: channelId,
            params: params
        )
    }
}
