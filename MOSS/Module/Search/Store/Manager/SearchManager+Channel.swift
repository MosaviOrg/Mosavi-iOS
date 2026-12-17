//
//  SearchManager+Channel.swift
//  MOSS
//

import MossKit
import MossClientCore

extension SearchManager {
    typealias SearchChannelModelsCompletion = ([SearchChannelModel]) -> Void

    struct SearchChannelPageResult {
        let page: Int
        let hasMore: Bool
        let models: [SearchChannelModel]
    }

    // MARK: - Channel

    /// Searches local channels, including channel names and channel remarks.
    public func searchChannel(
        text: String,
        completion: @escaping SearchChannelModelsCompletion
    ) {
        queue.async { [weak self] in
            guard let self else { return }
            let result = searchOpr.searchAllChannel(text)
            let channelModels = buildChannelModels(text: text, searchChannels: result)
            DispatchQueue.asyncMain {
                completion(channelModels)
            }
        }
    }

    /// Searches local channels saved to the address book.
    public func searchChannelInContacts(
        text: String,
        completion: @escaping SearchChannelModelsCompletion
    ) {
        queue.async { [weak self] in
            guard let self else { return }
            let result = searchOpr.searchChannelInContact(text)
            let channelModels = buildChannelModels(text: text, searchChannels: result)
            DispatchQueue.asyncMain {
                completion(channelModels)
            }
        }
    }

    /// Searches local channels the current user has joined.
    public func searchJoiningChannel(
        text: String,
        completion: @escaping SearchChannelModelsCompletion
    ) {
        queue.async { [weak self] in
            guard let self else { return }
            let result = searchOpr.searchChannelJoining(text)
            let channelModels = buildChannelModels(text: text, searchChannels: result)
            DispatchQueue.asyncMain {
                completion(channelModels)
            }
        }
    }

    /// Searches local channels the current user has joined and saved to the address book.
    public func searchJoiningChannelsInContacts(
        text: String,
        completion: @escaping SearchChannelModelsCompletion
    ) {
        queue.async { [weak self] in
            guard let self else { return }
            let result = searchOpr.searchChannelList(text, inContact: true, joining: true)
            let channelModels = buildChannelModels(text: text, searchChannels: result)
            DispatchQueue.asyncMain {
                completion(channelModels)
            }
        }
    }

    /// Searches remote unjoined channels and converts them to UI models.
    public func searchUnjoinedChannels(text: String) async -> [SearchChannelModel] {
        do {
            let result = try await searchOpr.searchUnjoinedChannels(keyword: text)
            return buildUnjoinedChannelModels(text: text, searchChannels: result)
        } catch {
            MSLogger.error("Search unjoined channels failed: \(error)", category: .network)
            return []
        }
    }

    /// Searches remote unjoined channels with paging and converts them to UI models.
    public func searchUnjoinedChannelPage(
        text: String,
        page: Int = 1,
        pageSize: Int = 20
    ) async -> SearchChannelPageResult {
        do {
            let response = try await searchOpr.searchUnjoinedChannelPage(
                keyword: text,
                page: page,
                pageSize: pageSize
            )
            let models = buildUnjoinedChannelModels(
                text: text,
                searchChannels: response.list
            )
            return SearchChannelPageResult(
                page: response.page,
                hasMore: response.hasMore,
                models: models
            )
        } catch {
            MSLogger.error("Search unjoined channel page failed: \(error)", category: .network)
            return SearchChannelPageResult(
                page: page,
                hasMore: false,
                models: []
            )
        }
    }

    /// Converts local channel search results to UI models.
    func buildChannelModels(
        text: String,
        searchChannels: [SearchOperator.SearchChannel]
    ) -> [SearchChannelModel] {
        var channelModels: [SearchChannelModel] = []
        searchChannels.forEach { searchChannel in
            let channelModel = SearchChannelModel(
                searchText: text,
                chatID: searchChannel.metadata.chatId,
                chatType: .channel
            )
            channelModel.updateMetadata(with: searchChannel.metadata)
            channelModels.append(channelModel)
        }
        return channelModels
    }

    /// Converts remote unjoined channel search results to UI models.
    func buildUnjoinedChannelModels(
        text: String,
        searchChannels: [SearchChannelItem]
    ) -> [SearchChannelModel] {
        return searchChannels.map { searchChannel in
            let channelModel = SearchChannelModel(
                searchText: text,
                chatID: searchChannel.channelId,
                chatType: .channel
            )
            channelModel.updateMetadata(with: searchChannel)
            return channelModel
        }
    }

    // MARK: - Channel Member

    struct SearchChannelUserPageResult {
        let page: Int
        let hasMore: Bool
        let models: [SearchUserModel]
    }

    /// Searches channel members with paging, keeping the page / hasMore returned by the API.
    public func searchChannelMemberPage(
        channelId: String,
        text: String,
        page: Int = 1,
        pageSize: Int = 20,
        mode: SearchChannelMemberMode? = nil
    ) async -> SearchChannelUserPageResult {
        do {
            let response = try await searchOpr.searchUserPageFromChannel(
                id: channelId,
                keyword: text,
                page: page,
                pageSize: pageSize,
                mode: mode
            )
            let models = buildChannelMemberModels(
                text: text,
                searchContacts: response.list.map { item in
                    return SearchOperator.SearchUser(metadata: item, user: item)
                }
            )
            return SearchChannelUserPageResult(
                page: response.page,
                hasMore: response.hasMore,
                models: models
            )
        } catch {
            MSLogger.error("Search channel member page failed: \(error)", category: .network)
            return SearchChannelUserPageResult(
                page: page,
                hasMore: false,
                models: []
            )
        }
    }

    /// Searches channel blocklist members with paging, keeping the page / hasMore returned by the API.
    public func searchChannelBlacklistPage(
        channelId: String,
        text: String,
        page: Int = 1,
        pageSize: Int = 20
    ) async -> SearchChannelUserPageResult {
        do {
            let response = try await searchOpr.searchBlacklistPageFromChannel(
                id: channelId,
                keyword: text,
                page: page,
                pageSize: pageSize
            )
            let models = buildChannelMemberModels(
                text: text,
                searchContacts: response.list.map { item in
                    return SearchOperator.SearchUser(metadata: item, user: item)
                }
            )
            return SearchChannelUserPageResult(
                page: response.page,
                hasMore: response.hasMore,
                models: models
            )
        } catch {
            MSLogger.error("Search channel blacklist page failed: \(error)", category: .network)
            return SearchChannelUserPageResult(
                page: page,
                hasMore: false,
                models: []
            )
        }
    }

    /// Converts channel member search results to contact UI models.
    func buildChannelMemberModels(
        text: String,
        searchContacts: [SearchOperator.SearchUser]
    ) -> [SearchUserModel] {
        var contactModels: [SearchUserModel] = []
        searchContacts.forEach { searchContact in
            let chatID = searchContact.metadata.chatId
            let contactModel = SearchUserModel(
                searchText: text,
                chatID: chatID
            )
            contactModel.updateMetadata(with: searchContact.metadata)
            contactModels.append(contactModel)
        }
        return contactModels
    }
}
