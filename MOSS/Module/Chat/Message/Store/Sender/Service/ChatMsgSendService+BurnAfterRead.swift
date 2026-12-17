//
//  ChatMsgSendService+BurnAfterRead.swift
//  MOSS
//

import MossClientDB

extension ChatMsgSendService {
    /// For a burn-after-reading message, send burnAt to the server after the message is sent
    /// This keeps burnAt reaching the server when messages are sent in the background
    ///
    /// - Parameters:
    ///   - messageID: event.id
    ///   - messageEntity: when sending a file, the id of messageEntity is the temporary message id
    func sendBurnAfterReadMessage(messageID: String, messageEntity: MessageEntity) {
        guard let ttl = messageEntity.extra?.barTTL else {
            return
        }
        let now = Date().currentTimestamp
        let burnAt = Int64(now) + Int64(ttl)
        switch messageEntity.chatType {
        case .dm:
            BARService?.readMessage(id: messageID, burnAt: burnAt)
        case .group:
            BARService?.readGroupMessage(id: messageID, burnAt: burnAt)
        case .team, .channel:
            break
        }
    }
}
