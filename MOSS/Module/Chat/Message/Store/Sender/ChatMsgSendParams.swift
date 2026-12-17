//
//  ChatMsgSendParams.swift
//  MOSS
//

import MossClientDB
import MossNostrKit

struct SendMsgParams {
    var plaintext: String
    var messageType: MessageType
    var quote: (id: String, pubkey: String)?
    var tagExtra: EventTagExtra?
    var extra: MessageExtra?

    init(
        plaintext: String,
        messageType: MessageType,
        quote: (id: String, pubkey: String)? = nil,
        tagExtra: EventTagExtra? = nil,
        extra: MessageExtra? = nil
    ) {
        self.plaintext = plaintext
        self.messageType = messageType
        self.quote = quote
        self.extra = extra
        self.tagExtra = tagExtra
    }

    init(msgEntity: MessageEntity) {
        self.plaintext = msgEntity.plaintext
        self.messageType = msgEntity.type
        if let q = msgEntity.quote {
            self.quote = (id: q.id, pubkey: q.pubkey ?? "")
        }
        self.extra = msgEntity.extra
        self.tagExtra = msgEntity.tagExtra
    }
}
