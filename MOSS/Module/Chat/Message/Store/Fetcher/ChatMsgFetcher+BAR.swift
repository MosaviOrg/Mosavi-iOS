//
//  ChatMsgFetcher+BAR.swift
//  MOSS
//

import MossClientNet

import MossClientDB

extension ChatMsgFetcher {
    /// Sorted by createdAt descending
    /// Queries local database messages and filters out burn-after-reading messages that expired on the server but are still unread locally
    internal func findMsgFromDbExcludeExpiredBARMessages(until: Int64?, limit: Int = 20) async throws -> [MessageEntity] {
        var result: [MessageEntity] = []
        var currentUntil = until
        var remainingLimit = limit
        // Use a fixed, larger query size to reduce loop iterations
        let DBFetchLimit = 80

        while remainingLimit > 0 {
            // Check whether the task was cancelled (tasks are cancelled on deinit)
            try Task.checkCancellation()
            // [9,8,7,6]
            let dbMsgs = messageOpr.listWith(chatId: chatId, limit: DBFetchLimit, until: currentUntil, deletedMsgAt: deletedMsgAt)

            guard let minCreatedAt = dbMsgs.last?.createdAt else {
                // No last item means the database has no more messages
                break
            }

            if currentUntil == minCreatedAt {
                // Avoid an infinite loop
                break
            }

            do {
                // [9,8] valid, [7,6] already expired
                let validMsgs = try await excludeExpiredBARMessages(dbMsgs)
                ChatILog("exclude Expired BAR Messages: fetched \(dbMsgs.count) msgs, valid \(validMsgs.count) msgs")
                if validMsgs.count > 0 {
                    result.append(contentsOf: validMsgs)
                }

                // If enough valid messages were fetched
                if validMsgs.count >= remainingLimit {
                    break
                }
                // Update parameters and keep querying
                remainingLimit -= validMsgs.count
                currentUntil = minCreatedAt
            } catch {
                ChatELog("exclude Expired BAR Messages error: \(error)")
                result.append(contentsOf: dbMsgs)
                break  // Break out of the loop on error
            }
        }

        return result
    }

    /// Filters out expired burn-after-reading messages and deletes the expired messages stored locally
    internal func excludeExpiredBARMessages(_ msgs: [MessageEntity]) async throws -> [MessageEntity] {
        // Select the unread burn-after-reading messages
        let unreadBARMsg = msgs.filter { $0.isBAR == true && $0.burnAt == 0 }
        guard !unreadBARMsg.isEmpty else { return msgs }
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return msgs
        }

        /* Get the event ID list of the messages (giftwrap id for groups) */
        let eventIds = getEventIds(msgs: unreadBARMsg)
        /* Query the burnAt status of the messages */
        let apiService = MossApiService(keyPair: keyPair)
        let responseData = try await apiService.queryBARStatus(eventIds: eventIds)

        /* Get the expired message IDs */
        let expiredMsgIds = getExpiredMsgIds(data: responseData)
        /* Delete the expired messages */
        MessageOpr.shared.delete(ids: expiredMsgIds)

        /* Filter expired messages out of msgs and return the result without them */
        let filteredMsgs = msgs.filter { !expiredMsgIds.contains($0.id) }
        return filteredMsgs
    }

    /// Gets the expired message ID list; groups use rumorID (msgID)
    private func getExpiredMsgIds(data: [BurnAfterReadResponseData]) -> [String] {
        var expiredMsgIds: [String] = []
        for item in data where item.state == .expired {
            expiredMsgIds.append(item.id)
        }

        if chatType == .group {
            // Groups look up the rumor id (msg id) via the giftwrap id
            let records = GiftWrapRecordOpr.shared.find(giftWrapIds: expiredMsgIds)
            let rumorIds = records.map { $0.rumorId }
            expiredMsgIds = rumorIds
        }
        return expiredMsgIds
    }

    /// Gets the event ID list; groups use msgId (rumorID) to look up the giftwrap id, DMs use the msg id
    private func getEventIds(msgs: [MessageEntity]) -> [String] {
        if chatType == .group {
            let rumorIds = msgs.compactMap { $0.id }
            let data = GiftWrapRecordOpr.shared.find(rumorIds: rumorIds)
            let giftWrapIds = data.map { $0.giftWrapId }
            return giftWrapIds
        }

        return msgs.map { $0.id }
    }
}
