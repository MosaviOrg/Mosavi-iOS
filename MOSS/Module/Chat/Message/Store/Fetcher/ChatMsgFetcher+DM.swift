//
//  ChatMsgFetcher+DM.swift
//  MOSS
//

import MossClientDB
import MossClientRelay
import Foundation
import MossNostrKit

extension ChatMsgFetcher {

    internal func initDmData() async -> [MessageEntity] {
        let limit = Self.InitMessageCount
        var result: [MessageEntity] = []

        // Sorted by createdAt descending
        let (fetchMsgs, isReachEnd) = findMsgFromDb(until: _until, limit: limit)
        ChatILog("chatMsgFetcher initDmData chatId: \(chatId), _until: \(_until ?? 0), _since: \(_since ?? 0), fetchMsgs: \(fetchMsgs.count)")
        if fetchMsgs.count < limit && isReachEnd {
            result = appendSpecialMsgs(until: _until ?? Int64(Date().currentTimestamp), msgs: fetchMsgs)
        } else {
            result = fetchMsgs
        }

        // result sorted by createdAt ascending
        result = result.reversed()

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
            // append msgs
            result += completedResult.msgs
        } else {
            reachTop = true
        }

        if result.count > 0 {
            return result
        }

        // If the database has no regular messages during initialization, fetch from the relay
        // msgsFromRelay sorted by createdAt ascending
        let msgsFromRelay = await loadmoreDm(until: Int64(Date().currentTimestamp), limit: limit)
        return msgsFromRelay
    }

    /// Gets the DM history messages
    /// The final result is sorted by createdAt ascending
    internal func loadmoreDm(until: Int64?, limit: Int = 20) async -> [MessageEntity] {
        var result: [MessageEntity] = []
        // Sorted by createdAt descending
        // [9,8,7,start,3,2,1]
        // A nil until avoids missing messages newer than the local time
        var (dbMsgs, isReachEnd) = findMsgFromDb(until: until, limit: limit)

        // [9,8,7,start]
        let msgsWillBeReturned = splitWithFlagS(dbMsgs)
        ChatILog("chatMsgFetcher loadmoreDm chatId: \(chatId), until: \(until ?? -1), dbMsgs: \(dbMsgs.count), msgsWillBeReturned: \(msgsWillBeReturned.count)")

        var _until = until ?? Int64(Date().currentTimestamp)

        let needFetchFromRelay =
            msgsWillBeReturned.count == 0 ||
            (!isReachEnd && msgsWillBeReturned.count < limit) ||
            msgsWillBeReturned.last?.extra?.fetchFlag == .start
        if needFetchFromRelay {
            _until = msgsWillBeReturned.last?.createdAt ?? _until

            do {
                // msgsFromRelay sorted descending
                // [start,6,5,4]
                let msgsFromRelay = try await fetchDmFromRelay(until: _until, limit: limit)
                ChatILog("chatMsgFetcher loadmoreDm chatId: \(chatId), until: \(_until), msgsFromRelay: \(msgsFromRelay.count)")

                if msgsFromRelay.count < limit {
                    // If the relay returns fewer than 20 messages, mark as reached the end
                    chatOpr.updateReachEnd(id: chatId, reachEnd: true)
                    isReachEnd = true
                } else {
                    // With 20 or more relay messages, the last one may be the greeting message

                    // Check whether the relay messages contain the greeting message
                    var hasGreeting = false
                    if msgsFromRelay.first(where: { $0.type == .greeting }) != nil {
                        hasGreeting = true
                    }
                    // If so, mark as reached the end and query some special messages from the database
                    if hasGreeting {
                        chatOpr.updateReachEnd(id: chatId, reachEnd: true)
                        isReachEnd = true
                    }
                }
                // [9,8,7,start,start,6,5,4]
                let r = msgsWillBeReturned + msgsFromRelay
                result = Array(r.prefix(limit))
            } catch {
                // Fetching relay data may fail due to network issues
                // In that case return the data already queried
                // [9,8,7,start,3,2,1]
                result = dbMsgs
            }
        } else {
            // No .start message
            // [9,8,7]
            result = dbMsgs
        }
        // If the end is reached and the last batch has fewer than 20 messages, query special messages
        if result.count < limit && isReachEnd {
            result = appendSpecialMsgs(until: _until, msgs: result)
        }
        ChatILog("chatMsgFetcher loadmoreDm chatId: \(chatId), until: \(_until), result: \(result.count)")
        return result.reversed()
    }

    /// The result is sorted by createdAt descending
    private func fetchDmFromRelay(until: Int64, limit: Int = 20) async throws -> [MessageEntity] {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return []
        }
        let fetch = GetDirectMessage()
        /// events sorted by createdAt descending
        let events = try await fetch.getAsync(
            myPubkey: keyPair.publicKeyHex,
            counterpartyPubkey: chatId,
            since: deletedMsgAt,
            until: until,
            limit: limit + 20
        )
        let messageEventHandler = MessageEventHandler(keyPair: keyPair)
        var data: [MessageEventHandler.ProcessMessage] = []

        let marker = MarkDenseFetchFlag()
        let markResult = marker.markFetchFlag(messages: events, diff: false)

        markResult.forEach { (event, extra) in
            if let result = try? messageEventHandler.processMessageEvent(event: event, extra: extra, from: .loadmore) {
                data.append(result)
            }
        }
        let msgs = messageOpr.insertMany(data: data.map { ($0.event, $0.plaintext, $0.extra) })
        // msgs sorted descending; take the smallest timestamp
        guard let min = msgs.last else {
            // Return directly if there are no messages
            return []
        }
        let minCreatedAt = min.createdAt

        // Filter out deleted messages
        // [9,8,7]
        var msgsExcludeDeleted = msgs.filter { $0.deletedAt == 0 }

        // If fewer than limit non-deleted messages remain, continue loading recursively with the _until above
        if msgsExcludeDeleted.count < limit {
            // Decrement until by 1 when loading recursively to avoid an infinite loop
            // [6,5,4]
            let newMsgsExcludeDeleted = try await fetchDmFromRelay(until: minCreatedAt - 1, limit: limit - msgsExcludeDeleted.count)
            msgsExcludeDeleted.append(contentsOf: newMsgsExcludeDeleted)
        }

        // The result is sorted by createdAt descending
        // [9,8,7,6,5,4]
        return Array(msgsExcludeDeleted.prefix(limit))
    }
}
