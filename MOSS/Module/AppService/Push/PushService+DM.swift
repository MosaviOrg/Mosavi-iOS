//
//  PushService+DM.swift
//  MOSS
//

import MossClientDB
import MossNostrKit

extension PushService {

    class func sendDMNotification(
        keyPair: KeyPair,
        event: NostrEvent,
        messageEntity: MessageEntity,
        content: String
    ) {
        // No need to send push for self
        if keyPair.publicKeyHex == messageEntity.chatId {
            return
        }
        let extra = messageEntity.type == .voice
            ? PushMessageExtra.voiceMsgExtra(duration: messageEntity.duration ?? 0)
            : PushMessageExtra()
        let params = PushMessageParams(
            msgType: messageEntity.type.rawValue,
            chatType: ChatType.dm.rawValue,
            chatId: messageEntity.chatId,
            username: userName(for: keyPair),
            content: content,
            eventId: event.id,
            kind: event.kind.rawValue,
            pubkey: keyPair.publicKeyHex,
            extra: extra.toJsonString()
        )
        pushMessage(params: params, keyPair: keyPair)
    }

    class func sendDMRecallNotification(
        keyPair: KeyPair,
        chatId: String,
        eventId: String,
        eventKind: EventKind? = nil
    ) {
        // No need to send push for self
        if keyPair.publicKeyHex == chatId {
            return
        }
        let params = PushMessageParams(
            msgType: PushMessageType.recall.rawValue,
            chatType: ChatType.dm.rawValue,
            chatId: chatId,
            username: userName(for: keyPair),
            content: "",
            eventId: eventId,
            kind: eventKind?.rawValue
        )
        pushMessage(params: params, keyPair: keyPair)
    }

    class func sendRequestNotification(keyPair: KeyPair, pubkey: String) {
        let params = PushMessageParams(
            msgType: PushMessageType.sendRequest.rawValue,
            chatType: ChatType.dm.rawValue,
            chatId: pubkey,
            username: userName(for: keyPair),
            content: "",
            eventId: ""
        )
        pushMessage(params: params, keyPair: keyPair)
    }

}
