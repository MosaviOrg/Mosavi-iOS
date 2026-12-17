//
//  PushService+Channel.swift
//  MOSS
//

import MossClientDB
import MossNostrKit

extension PushMessageParams {
    func appendChannelPushParams(channelId: String) -> PushMessageParams {
        var _params = self
        let channelEntity = ChannelMetadataOpr.shared.find(id: channelId)
        _params.channelName = channelEntity?.name ?? ""
        return _params
    }
}

extension PushService {
    class func sendChannelNotification(
        keyPair: KeyPair,
        event: NostrEvent,
        userName: String,
        messageEntity: MessageEntity,
        mentions: [String] = [],
        content: String
    ) {
        let extraString: String?
        if messageEntity.type == .voice {
            let extra = PushMessageExtra.voiceMsgExtra(duration: messageEntity.duration ?? 0)
            extraString = extra.toJsonString()
        } else {
            extraString = nil
        }
        var params = PushMessageParams(
            msgType: messageEntity.type.rawValue,
            chatType: ChatType.channel.rawValue,
            chatId: messageEntity.chatId,
            username: userName,
            content: content,
            eventId: event.id,
            pubkey: keyPair.publicKeyHex,
            extra: extraString,
            mentions: mentions
        )
        params = params.appendChannelPushParams(channelId: messageEntity.chatId)
        pushMessage(params: params, keyPair: keyPair)
    }

    class func sendChannelRecallNotification(
        keyPair: KeyPair,
        eventId: String,
        eventKind: EventKind? = nil,
        chatId: String,
        userName: String
    ) {
        var params = PushMessageParams(
            msgType: PushMessageType.recall.rawValue,
            chatType: ChatType.channel.rawValue,
            chatId: chatId,
            username: userName,
            content: "",
            eventId: eventId,
            kind: eventKind?.rawValue,
            pubkey: keyPair.publicKeyHex,
            mentions: []
        )
        params = params.appendChannelPushParams(channelId: chatId)
        pushMessage(params: params, keyPair: keyPair)
    }
}
