//
//  ChatMsgFetcher+Team.swift
//  MOSS
//

import MossClientDB
import Foundation
import MossNostrKit

extension ChatMsgFetcher {
    internal func initTeamData() async -> [MessageEntity] {
        let limit = Self.InitMessageCount
        var result: [MessageEntity] = []

        // Sorted by createdAt descending
        let (fetchMsgs, _) = findMsgFromDb(until: _until, limit: limit)
        ChatILog("chatMsgFetcher initTeamData chatId: \(chatId), _until: \(_until ?? 0), _since: \(_since ?? 0), fetchMsgs: \(fetchMsgs.count)")

        // result sorted by createdAt ascending
        result = fetchMsgs.reversed()

        reachTop = true

        return result
    }

    /// Gets the DM history messages
    /// The final result is sorted by createdAt ascending
    internal func loadmoreTeam(until: Int64?, limit: Int = 20) async -> [MessageEntity] {
        var result: [MessageEntity] = []
        // Sorted by createdAt descending
        // [9,8,7,6,5,4,3,2,1]
        let (dbMsgs, _) = findMsgFromDb(until: until, limit: limit)

        ChatILog("chatMsgFetcher loadmoreTeam chatId: \(chatId), until: \(until ?? -1), dbMsgs: \(dbMsgs.count)")

        if dbMsgs.count < limit {
            let serverMsgs = await loadmoreTeamFromApi(limit: limit)
            result = dbMsgs + serverMsgs
        } else {
            result = dbMsgs
        }

        ChatILog("chatMsgFetcher loadmoreTeam chatId: \(chatId), until: \(until ?? -1), result: \(result.count)")
        return result.reversed()
    }

    /// Fetches older team messages from the API
    /// The since API parameter is the message id, not the message createdAt
    /// So fetch the first message first and use its id as since
    internal func loadmoreTeamFromApi(limit: Int = 20) async -> [MessageEntity] {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return []
        }
        /* Get the first message and use its id as since */
        let firstMsg = messageOpr.getFirstMsg(chatId: chatId)
        guard let firstMsgId = firstMsg?.id else {
            return []
        }
        let since = Int(firstMsgId)
        let teamService = TeamService(keyPair: keyPair)
        var msgEntities = try? await teamService.getSessionMessages(id: chatId, since: since, limit: limit, order: .desc)
        // The message time must be greater than `deletedMsgAt`
        msgEntities = msgEntities?.filter { $0.createdAt > deletedMsgAt }

        if let msgEntities, msgEntities.count > 0 {
            messageOpr.insertServerMsg(entities: msgEntities)
            return msgEntities
        } else {
            return []
        }
    }
}
