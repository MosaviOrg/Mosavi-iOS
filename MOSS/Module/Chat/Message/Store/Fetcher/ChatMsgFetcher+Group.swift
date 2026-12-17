//
//  ChatMsgFetcher+Group.swift
//  MOSS
//

import MossClientDB
import MossClientRelay
import Foundation
import MossNostrKit

extension ChatMsgFetcher {
    var groupKeyOpr: GroupKeyOpr {
        GroupKeyOpr.shared
    }

    internal func initGmData() async -> [MessageEntity] {
        let limit = Self.InitMessageCount
        var result: [MessageEntity] = []

        // Sorted by createdAt descending
        let (fetchMsgs, _) = findMsgFromDb(until: _until, limit: limit)
        ChatILog("chatMsgFetcher initGmData chatId: \(chatId), _until: \(_until ?? 0), _since: \(_since ?? 0), fetchMsgs: \(fetchMsgs.count)")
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
        let msgsFromRelay = await loadmoreGroup(until: Int64(Date().currentTimestamp), limit: limit)
        return msgsFromRelay
    }

    /// Gets the DM history messages
    /// The final result is sorted by createdAt ascending
    internal func loadmoreGroup(until: Int64?, limit: Int = 20) async -> [MessageEntity] {
        var result: [MessageEntity] = []
        // Sorted by createdAt descending
        // [9,8,7,start,3,2,1]
        let (dbMsgs, isReachEnd) = findMsgFromDb(until: until, limit: limit)

        // [9,8,7,start]
        let msgsWillBeReturned = splitWithFlagS(dbMsgs)
        ChatILog("chatMsgFetcher loadmoreGroup chatId: \(chatId), until: \(until ?? -1), dbMsgs: \(dbMsgs.count), msgsWillBeReturned: \(msgsWillBeReturned.count)")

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
                let msgsFromRelay = try await fetchGmFromRelay(until: _until, limit: limit)
                ChatILog("chatMsgFetcher loadmoreGroup chatId: \(chatId), until: \(_until), msgsFromRelay: \(msgsFromRelay.count)")

                if msgsFromRelay.count < limit {
                    // If the relay returns fewer than 20 messages, mark as reached the end
                    chatOpr.updateReachEnd(id: chatId, reachEnd: true)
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
        ChatILog("chatMsgFetcher loadmoreGroup chatId: \(chatId), until: \(until ?? -1), result: \(result.count)")
        return result.reversed()
    }

    /// The result is sorted by createdAt ascending
    private func fetchGmFromRelay(until: Int64, limit: Int = 20) async throws -> [MessageEntity] {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return []
        }
        // Get all genkeys of the group
        // XXX: optimize; perhaps only fetch the genkey of the current message and genkeys older than it
        let genkeys = groupKeyOpr.findGenkeys(id: chatId)
        let genPubkeys = genkeys.map { $0.pubkey }

        let fetch = GetGroupMessage()
        /// events sorted by createdAt descending
        let events = try await fetch.getAsync(
            genPubkeys: genPubkeys,
            since: deletedMsgAt,
            until: until,
            limit: limit + 20,
            from: .loadmore
        )

        var rumorEvents: [MessageEventOfGroup] = []
        // Find the genkey matching receiverPubkey in genkeys
        // After extracting the rumor event, convert it to MessageEventOfGroup
        for e in events {
            if let event = e as? GiftWrapEvent,
                let receiverPubkey = event.firstValueForTagName(.pubkey),
                let genkeyEntity = genkeys.first(where: { $0.pubkey == receiverPubkey }),
                let genkey = KeyPair(privateKeyHex: genkeyEntity.privkey),
                let rumor = try? event.unsealedRumor(using: genkey),
                let gmEvent = GiftWrapEventHandler.parseToGroupMessageEvent(rumor) {
                // Save the giftWrap-to-rumor mapping
                GiftWrapEventHandler.recordGiftWrapEventIfNeeded(rumor: rumor, event: event)
                rumorEvents.append(gmEvent)
            } else if let event = e as? MessageEventOfGroup {
                rumorEvents.append(event)
            }
        }

        var data: [MessageEventHandler.ProcessMessage] = []
        let messageEventHandler = MessageEventHandler(keyPair: keyPair)

        let marker = MarkDenseFetchFlag()
        let markResult = marker.markFetchFlag(messages: rumorEvents, diff: false)

        markResult.forEach { (event, extra) in
            if let result = try? messageEventHandler.processMessageEvent(event: event, extra: extra, from: .loadmore) {
                data.append(result)
            }
        }
        let msgs = messageOpr.insertMany(data: data.map { ($0.event, $0.plaintext, $0.extra) })
        // giftWrapEvents are sorted descending; take the smallest timestamp
        // The timestamp is used for recursive relay loading, so use the createdAt of the last giftWrapEvents event rather than that of msgs (rumor)
        guard let min = events.last else {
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
            let newMsgsExcludeDeleted = try await fetchGmFromRelay(until: minCreatedAt - 1, limit: limit - msgsExcludeDeleted.count)
            // newMsgsExcludeDeleted is sorted ascending; reverse it and append to msgs
            msgsExcludeDeleted.append(contentsOf: newMsgsExcludeDeleted)
        }

        // The result is sorted by createdAt ascending
        // [9,8,7,6,5,4]
        return Array(msgsExcludeDeleted.prefix(limit))
    }
}
