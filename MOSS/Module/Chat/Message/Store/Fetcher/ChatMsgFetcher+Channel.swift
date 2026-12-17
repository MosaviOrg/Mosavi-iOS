//
//  ChatMsgFetcher+Channel.swift
//  MOSS
//

import MossClientNet

import MossClientDB
import MossClientRelay
import Foundation
import MossNostrKit

extension ChatMsgFetcher {
    internal func initChannelData() async -> [MessageEntity] {
        let limit = Self.InitMessageCount
        var result: [MessageEntity] = []

        // Sorted by createdAt descending
        let (fetchMsgs, _) = findMsgFromDb(until: _until, limit: limit)
        ChatILog("chatMsgFetcher initChannelData chatId: \(chatId), _until: \(_until ?? 0), _since: \(_since ?? 0), fetchMsgs: \(fetchMsgs.count)")

        // Sorted by createdAt ascending
        result = fetchMsgs.reversed()

        // _since exists: supports entering the message page from search
        if let _since {
            // Sorted by createdAt ascending
            let pollingMsgs = messageOpr.listWith(
                chatId: chatId,
                limit: limit,
                since: _since,
                deletedMsgAt: deletedMsgAt
            )
            // Fill in the new messages of that second when the whole page falls within the same second.
            let completedResult = completeMessagesWithSameCreatedAt(
                pollingMsgs,
                limit: limit,
                direction: .newer
            )
            // update _since
            if let nextCreatedAt = completedResult.nextCreatedAt {
                self._since = nextCreatedAt
            }
            // update reachTop
            reachTop = pollingMsgs.count < limit
            result += completedResult.msgs
        } else {
            reachTop = true
        }

        if result.count > 0 {
            return result
        }

        // If the database has no regular messages during initialization, fetch from the API
        return await loadmoreChannel(until: Int64(Date().currentTimestamp), limit: limit)
    }

    /// Gets the channel history messages
    /// The final result is sorted by createdAt ascending
    internal func loadmoreChannel(until: Int64?, limit: Int = 20) async -> [MessageEntity] {
        var result: [MessageEntity] = []
        // Sorted by createdAt descending
        // [9,8,7,start,3,2,1]
        let (dbMsgs, isReachEnd) = findMsgFromDb(until: until, limit: limit)

        // [9,8,7,start]
        let msgsWillBeReturned = splitWithFlagS(dbMsgs)
        ChatILog("chatMsgFetcher loadmoreChannel chatId: \(chatId), until: \(until ?? -1), dbMsgs: \(dbMsgs.count), msgsWillBeReturned: \(msgsWillBeReturned.count)")

        var _until = until ?? Int64(Date().currentTimestamp)

        let needFetchFromApi =
            msgsWillBeReturned.count == 0 || (!isReachEnd && msgsWillBeReturned.count < limit) || msgsWillBeReturned.last?.extra?.fetchFlag == .start
        if needFetchFromApi {
            _until = msgsWillBeReturned.last?.createdAt ?? _until

            do {
                // msgsFromApi sorted descending
                // [start,6,5,4]
                let msgsFromApi = try await fetchChannelFromApi(until: _until, limit: limit)
                ChatILog("chatMsgFetcher loadmoreChannel chatId: \(chatId), until: \(_until), msgsFromApi: \(msgsFromApi.count)")

                if msgsFromApi.count < limit {
                    // If the API returns fewer than limit messages, mark as reached the end
                    chatOpr.updateReachEnd(id: chatId, reachEnd: true)
                }
                // [9,8,7,start,start,6,5,4]
                let r = msgsWillBeReturned + msgsFromApi
                result = Array(r.prefix(limit))
            } catch {
                // Fetching API data may fail due to network issues
                // In that case return the data already queried
                result = dbMsgs
            }
        } else {
            // No .start message
            // [9,8,7]
            result = dbMsgs
        }
        ChatILog("chatMsgFetcher loadmoreChannel chatId: \(chatId), until: \(until ?? -1), result: \(result.count)")
        return result.reversed()
    }

    /// The result is sorted by createdAt descending
    private func fetchChannelFromApi(until: Int64, limit: Int = 20) async throws -> [MessageEntity] {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return []
        }
        let pageSize = limit + 20
        let params = ChatMessageHistoryRequestParams(
            since: until * 1000,
            chatId: chatId,
            direction: .before,
            pageSize: pageSize
        )
        let response = try await MossApiService(keyPair: keyPair).chatMessageHistory(params: params)
        let isReachEnd = response.events.count < pageSize

        /// events sorted by createdAt descending
        let events = response.events
            .map { $0.convertToSubEvent() }
            .compactMap { $0 as? MessageEventOfChannel }
            .filter { $0.createdAt > deletedMsgAt }
            .sorted { $0.createdAt > $1.createdAt }

        guard !events.isEmpty else {
            return []
        }

        var data: [MessageEventHandler.ProcessMessage] = []
        let messageEventHandler = MessageEventHandler(keyPair: keyPair)

        let marker = MarkDenseFetchFlag()
        let markResult = marker.markFetchFlag(messages: events, diff: false)

        markResult.forEach { (event, extra) in
            if let result = try? messageEventHandler.processMessageEvent(event: event, extra: extra, from: .loadmore) {
                data.append(result)
            }
        }
        let msgs = messageOpr.insertMany(data: data.map { ($0.event, $0.plaintext, $0.extra) })

        // Filter out deleted messages
        // [9,8,7]
        var msgsExcludeDeleted = msgs.filter { $0.deletedAt == 0 }

        // If fewer than limit non-deleted messages remain, keep filling from the API.
        if msgsExcludeDeleted.count < limit, !isReachEnd, let minCreatedAt = events.last?.createdAt {
            // Decrement until by 1 when loading recursively to avoid an infinite loop
            // [6,5,4]
            let newMsgsExcludeDeleted = try await fetchChannelFromApi(until: minCreatedAt - 1, limit: limit - msgsExcludeDeleted.count)
            msgsExcludeDeleted.append(contentsOf: newMsgsExcludeDeleted)
        }

        // The result is sorted by createdAt descending
        // [9,8,7,6,5,4]
        return Array(msgsExcludeDeleted.prefix(limit))
    }

    /// For testing: queries channel history messages from the relay without saving them.
    private func fetchMsgFromRelay(until: Int64 = 0, limit: Int = 20) async throws -> [MessageEventOfChannel] {
        let fetch = GetChannelMessage()
        let events = try await fetch.getAsync(
            channelId: chatId,
            since: nil,
            until: until,
            limit: limit
        )
        return events
    }
}
