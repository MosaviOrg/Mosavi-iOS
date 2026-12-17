//
//  SearchOperator+Channel.swift
//  MOSS
//

import MossClientNet

import MossClientDB

extension SearchOperator {
    private var channelNameFTSOpr: ChannelNameFTSOpr {
        return ChannelNameFTSOpr.shared
    }

    // MARK: - search channel member

    /// Searches members of the given channel with paging
    func searchUserPageFromChannel(
        id channelId: String,
        keyword: String,
        page: Int = 1,
        pageSize: Int = 20,
        mode: SearchChannelMemberMode? = nil
    ) async throws -> SearchChannelMembersResponseData {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return SearchChannelMembersResponseData(
                page: page,
                pageSize: pageSize,
                hasMore: false,
                list: []
            )
        }
        let apiService = MossApiService(keyPair: keyPair)
        let params = SearchPageRequestParams(
            keyword: keyword,
            page: page,
            pageSize: pageSize,
            mode: mode
        )
        let response = try await apiService.searchChannelMembers(
            channelId: channelId,
            params: params
        )
        return response
    }

    /// Searches the blocklist of the given channel with paging
    func searchBlacklistPageFromChannel(
        id channelId: String,
        keyword: String,
        page: Int = 1,
        pageSize: Int = 20
    ) async throws -> SearchChannelBlacklistResponseData {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return SearchChannelBlacklistResponseData(
                page: page,
                pageSize: pageSize,
                hasMore: false,
                list: []
            )
        }
        let apiService = MossApiService(keyPair: keyPair)
        let params = SearchPageRequestParams(
            keyword: keyword,
            page: page,
            pageSize: pageSize
        )
        let response = try await apiService.searchChannelBlacklist(
            channelId: channelId,
            params: params
        )
        return response
    }

    // MARK: - search channel

    /// Searches unjoined public channels (first-screen aggregated search)
    func searchUnjoinedChannels(
        keyword: String,
        page: Int = 1,
        pageSize: Int = 20
    ) async throws -> [SearchChannelItem] {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return []
        }
        let apiService = MossApiService(keyPair: keyPair)
        let params = SearchAggregateRequestParams(
            keyword: keyword,
            page: page,
            pageSize: pageSize
        )
        let response = try await apiService.searchAggregate(params: params)
        return response.unjoinedChannelList
    }

    /// Searches unjoined public channels with paging
    func searchUnjoinedChannelPage(
        keyword: String,
        page: Int = 1,
        pageSize: Int = 20
    ) async throws -> SearchChannelsPageResponseData {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return SearchChannelsPageResponseData(
                page: page,
                pageSize: pageSize,
                hasMore: false,
                list: []
            )
        }
        let apiService = MossApiService(keyPair: keyPair)
        let params = SearchChannelsPageRequestParams(
            keyword: keyword,
            page: page,
            pageSize: pageSize,
            scope: .unjoined
        )
        return try await apiService.searchChannelsPage(params: params)
    }

    /// Searches channel names and remarks
    func searchAllChannel(_ keyword: String) -> [SearchChannel] {
        var result: [SearchChannel] = []
        if let data = try? channelNameFTSOpr.search(keyword: keyword) {
            data.forEach { metadata in
                let searchChannel = SearchChannel(metadata: metadata)
                result.append(searchChannel)
            }
        }
        return result
    }

    /// Searches channels saved in the address book
    func searchChannelInContact(_ keyword: String) -> [SearchChannel] {
        var result: [SearchChannel] = []
        if let data = try? channelNameFTSOpr.search(keyword: keyword) {
            data.forEach { metadata in
                if metadata.saveToContacts == true {
                    let searchChannel = SearchChannel(metadata: metadata)
                    result.append(searchChannel)
                }
            }
        }
        return result
    }

    /// Searches channels the current user is joining
    func searchChannelJoining(_ keyword: String) -> [SearchChannel] {
        var result: [SearchChannel] = []
        if let data = try? channelNameFTSOpr.search(keyword: keyword) {
            data.forEach { metadata in
                if ChannelMemberOpr.shared.findSelf(channelId: metadata.id) != nil {
                    let searchChannel = SearchChannel(metadata: metadata)
                    result.append(searchChannel)
                }
            }
        }
        return result
    }

    /// Searches the current user's channel list
    /// - Parameters:
    /// - keyword: Search keyword
    /// - inContact: Whether the channel is in the address book
    /// - joining: Whether it is a channel being joined
    func searchChannelList(_ keyword: String, inContact: Bool = false, joining: Bool = false) -> [SearchChannel] {
        var result: [SearchChannel] = []
        guard let data = try? channelNameFTSOpr.search(keyword: keyword) else {
            return result
        }
        result = data.compactMap { metadata in
            if inContact && metadata.saveToContacts != true {
                return nil
            }
            if joining && ChannelMemberOpr.shared.findSelf(channelId: metadata.id) == nil {
                return nil
            }
            return SearchChannel(metadata: metadata)
        }
        return result
    }
}
