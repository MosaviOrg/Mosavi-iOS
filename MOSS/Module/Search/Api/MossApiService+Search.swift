//
//  MossApiService+Search.swift
//  MOSS
//

import MossClientNet

extension MossApiService {
    /// Aggregated search
    func searchAggregate(
        params: SearchAggregateRequestParams
    ) async throws -> SearchAggregateResponseData {
        let api = MossSearchApi(type: .searchAggregate(params: params))
        let data: SearchAggregateResponseData = try await fetchData(api)
        return data
    }

    /// Paged channel search
    func searchChannelsPage(
        params: SearchChannelsPageRequestParams
    ) async throws -> SearchChannelsPageResponseData {
        let api = MossSearchApi(type: .searchChannelsPage(params: params))
        let data: SearchChannelsPageResponseData = try await fetchData(api)
        return data
    }

    /// Search members within a channel
    func searchChannelMembers(
        channelId: String,
        params: SearchPageRequestParams
    ) async throws -> SearchChannelMembersResponseData {
        let api = MossSearchApi(type: .searchChannelMembers(channelId: channelId, params: params))
        let data: SearchChannelMembersResponseData = try await fetchData(api)
        return data
    }

    /// Search a channel's blocklist
    func searchChannelBlacklist(
        channelId: String,
        params: SearchPageRequestParams
    ) async throws -> SearchChannelBlacklistResponseData {
        let api = MossSearchApi(type: .searchChannelBlacklist(channelId: channelId, params: params))
        let data: SearchChannelBlacklistResponseData = try await fetchData(api)
        return data
    }
}
