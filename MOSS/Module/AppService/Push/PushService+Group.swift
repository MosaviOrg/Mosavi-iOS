//
//  PushService+group.swift
//  MOSS
//

import MossClientDB
import MossNostrKit

extension PushMessageParams {
    func appendGroupPushParams(groupID: String) -> PushMessageParams {
        var _params = self
        let groupEntity = GroupMetadataOpr.shared.find(id: groupID)
        let genPubkey = try? GroupHelper.getNewestGenkey(groupID).publicKeyHex
        _params.groupName = groupEntity?.groupName ?? ""
        _params.genPubkey = genPubkey
        return _params
    }
}

extension PushService {
    static func groupEventRumorKind(event: NostrEvent) -> EventKind {
        if let kindTagValue = event.firstValueForTagName(.kind),
           let tagIntValue = Int(kindTagValue) {
            return EventKind(rawValue: tagIntValue)
        }
        return .groupMessage
    }

    class func sendGroupNotification(
        keyPair: KeyPair,
        event: NostrEvent,
        userName: String,
        messageEntity: MessageEntity,
        mentions: [String] = [],
        content: String
    ) {
        let eventKind = groupEventRumorKind(event: event)
        let extra = messageEntity.type == .voice
            ? PushMessageExtra.voiceMsgExtra(duration: messageEntity.duration ?? 0)
            : PushMessageExtra()
        var params = PushMessageParams(
            msgType: messageEntity.type.rawValue,
            chatType: ChatType.group.rawValue,
            chatId: messageEntity.chatId,
            username: userName,
            content: content,
            eventId: event.id,
            kind: eventKind.rawValue,
            // Public key of the message sender
            pubkey: keyPair.publicKeyHex,
            extra: extra.toJsonString(),
            mentions: mentions
        )
        params = params.appendGroupPushParams(groupID: messageEntity.chatId)
        pushMessage(params: params, keyPair: keyPair)
    }

    class func sendGroupRecallNotification(
        keyPair: KeyPair,
        eventId: String,
        eventKind: EventKind? = nil,
        chatId: String,
        groupName: String,
        userName: String
    ) {
        let params = PushMessageParams(
            msgType: PushMessageType.recall.rawValue,
            chatType: ChatType.group.rawValue,
            chatId: chatId,
            username: userName,
            content: "",
            eventId: eventId,
            kind: eventKind?.rawValue,
            groupName: groupName,
            mentions: []
        )
        pushMessage(params: params, keyPair: keyPair)
    }

}
