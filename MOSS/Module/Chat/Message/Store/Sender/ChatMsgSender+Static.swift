//
//  ChatMsgSender+Static.swift
//  MOSS
//

import MossClientDB
import MossNostrKit

extension ChatMsgSender {

    @discardableResult
    static func sendMsg(
        chatId: String,
        chatType: ChatType,
        params: SendMsgParams,
        keyPair: KeyPair? = nil
    ) throws -> MessageEntity {
        guard let keyPair = keyPair ?? AccountServiceInstance()?.keyPair else {
            throw ChatMsgSendSerivceError.noKeyPair
        }
        let sender = ChatMsgSender(chatId: chatId, chatType: chatType, keyPair: keyPair)
        return try sender.sendMsg(params: params)
    }
}
