//
//  ChannelService+MessageSync.swift
//  MOSS
//

import MossClientDB
import MossClientRelay
import Foundation
import MossNostrKit

private struct ChatMessageSyncRequestContext {
    let channels: [ChatMessageSyncChannelRequest]
    let unreadCounts: [String: Int]
}

extension SettingsEntityName {
    /// Channel message sync: server millisecond timestamp of the last sync
    static var sinceOfChannelMessageSync = registerName("sinceOfChannelMessageSync")
    /// Channel message event sync: server millisecond timestamp of the last sync
    static var sinceOfChannelMessageEventSync = registerName("sinceOfChannelMessageEventSync")
}

extension ChannelService {
    /// Aggregate-fetch the latest channel messages and unread counts during the Awaken phase.
    func syncChannelLatestMessagesAndUnreadCounts() async throws {
        let requestContext = makeMessageSyncRequestContext()

        // The API `since` uses a millisecond timestamp.
        let since: Int64 = SettingsOpr.shared.findByName(name: .sinceOfChannelMessageSync) ?? 0
        // event.createdAt is a second-level timestamp, and internal comparisons use second-level timestamps.
        var latestEventCreatedAt = since / 1000

        do {
            let firstParams = ChatMessageSyncRequestParams.first(since: since, channels: requestContext.channels)
            var response = try await apiService.chatMessageSync(params: firstParams)
            latestEventCreatedAt = max(latestEventCreatedAt, response.maxEventCreatedAt())
            handleMessageSyncResponse(response, localUnreadCounts: requestContext.unreadCounts)

            while response.hasMore {
                let nextPage = response.page + 1
                let pageParams = ChatMessageSyncRequestParams.pagination(
                    requestId: response.requestId,
                    page: nextPage
                )
                response = try await apiService.chatMessageSync(params: pageParams)
                latestEventCreatedAt = max(latestEventCreatedAt, response.maxEventCreatedAt())
                handleMessageSyncResponse(response, localUnreadCounts: requestContext.unreadCounts)
            }
        } catch {
            ChatELog("ChannelService syncChannelLatestMessagesAndUnreadCounts error: \(error)")
            return
        }

        if latestEventCreatedAt > 0 {
            try SettingsOpr.shared.upsert(name: .sinceOfChannelMessageSync, value: latestEventCreatedAt * 1000)
        }
    }

    /// Silently and incrementally sync, in the background, all message events of the channels the user has joined.
    func syncJoinedChannelMessageEvents() async throws {
        var since: Int64 = SettingsOpr.shared.findByName(name: .sinceOfChannelMessageEventSync) ?? 0
        var nextSince = since

        do {
            while true {
                let params = ChatMessageEventSyncRequestParams(since: since)
                let response = try await apiService.chatMessageEventSync(params: params)
                publishChannelMessageEvents(response.events)

                nextSince = response.nextSince
                guard response.hasMore else {
                    break
                }
                since = response.nextSince
            }
        } catch {
            ChatELog("ChannelService syncJoinedChannelMessageEvents error: \(error)")
            return
        }

        if nextSince > 0 {
            try SettingsOpr.shared.upsert(name: .sinceOfChannelMessageEventSync, value: nextSince)
        }
    }
}

extension ChannelService {
    fileprivate func makeMessageSyncRequestContext() -> ChatMessageSyncRequestContext {
        var unreadCounts: [String: Int] = [:]
        let joiningChannels = ChannelMetadataOpr.shared.listJoiningChannels()
        let channelIds = joiningChannels.map { $0.id }
        let chats = Dictionary(uniqueKeysWithValues: ChatOpr.shared.findWithoutMetadata(ids: channelIds).map { ($0.id, $0) })
        let channels = joiningChannels.map { channel in
            let chat = chats[channel.id]
            let lastReadAt = chat?.lastReadedAt ?? 0
            unreadCounts[channel.id] = chat?.unreadCount ?? 0
            // lastReadAt uses a second-level timestamp.
            return ChatMessageSyncChannelRequest(chatId: channel.id, lastReadAt: lastReadAt)
        }
        return ChatMessageSyncRequestContext(channels: channels, unreadCounts: unreadCounts)
    }

    fileprivate func handleMessageSyncResponse(
        _ response: ChatMessageSyncResponseData,
        localUnreadCounts: [String: Int]
    ) {
        for item in response.list {
            // If the server's unread count differs from the local one, update with the server's value and post the unread count change notification
            if localUnreadCounts[item.chatId] != item.unreadCount {
                try? ChatOpr.shared.update(
                    id: item.chatId,
                    unreadCount: item.unreadCount,
                    isNotify: true
                )
            }
            publishChannelMessageEvents(item.eventList)
        }
    }

    func publishChannelMessageEvents(_ events: [NostrEvent]) {
        for event in events {
            RelayEventPublisher.shared.send(event.convertToSubEvent(), from: .newestTask)
        }
    }
}

private extension ChatMessageSyncResponseData {
    func maxEventCreatedAt() -> Int64 {
        list.flatMap { $0.eventList }
            .map { $0.createdAt }
            .max() ?? 0
    }
}
