//
//  MessageTextModel+Load.swift
//  MOSS
//

import MossClientDB
import MossClientRelay
import MossNostrKit

extension MessageTextModel {
    static var eventIntegrityKey: UInt8 = 0
    var eventIntegrity: Bool {
        get {
            objc_getAssociatedObject(self, &Self.eventIntegrityKey) as? Bool ?? true
        }
        set {
            objc_setAssociatedObject(self, &Self.eventIntegrityKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    func downloadEvent() async -> Bool {
        guard let entity = MessageOpr.shared.find(id: messageID),
              let eventId = findEventId(entity: entity) else {
            return false
        }
        guard entity.extra?.eventIntegrity == false else {
            return true
        }
        eventIntegrity = false
        let filter = Filter(ids: [eventId])
        let fetcher = EventsFetcher()
        guard let result = try? await fetcher.fetchAsync(filters: [filter]) else {
            ChatILog("MessageTextModel download message event failed")
            return false
        }
        if let event = result.first {
            ChatILog("MessageTextModel download message event success id: \(event.id), kind: \(event.kind.rawValue)")
            handleEvent(event: event, oldEntity: entity)
            eventIntegrity = true
            return true
        }
        return false
    }

    func preloadEventIfNeeded(entity: MessageEntity) {
        guard let eventId = findEventId(entity: entity) else {
            return
        }
        guard entity.extra?.eventIntegrity == false else {
            return
        }
        eventIntegrity = false
        Task {
            let filter = Filter(ids: [eventId])
            let fetcher = EventsFetcher()
            let events = try? await fetcher.fetchAsync(filters: [filter])
            if let event = events?.first {
                ChatILog("MessageTextModel preload message event success id: \(event.id), kind: \(event.kind.rawValue)")
                handleEvent(event: event, oldEntity: entity)
                eventIntegrity = true
            }
        }
    }

    private func findEventId(entity: MessageEntity) -> String? {
        switch entity.chatType {
        case .dm:
            return entity.id
        case .channel:
            return entity.id
        case .group:
            let rumorId = entity.id
            guard let giftWrapRecord = GiftWrapRecordOpr.shared.find(rumorId: rumorId) else {
                return nil
            }
            return giftWrapRecord.giftWrapId
        case .team:
            return nil
        }
    }

    private func handleEvent(event: NostrEvent, oldEntity: MessageEntity) {
        switch event.kind {
        case .directMessage:
            if let dmEvent = event as? DirectMessageEvent {
                handleDMEvent(event: dmEvent, oldEntity: oldEntity)
            }
        case .burnAfterReadMsg:
            if let barEvent = event as? BurnAfterReadMsgEvent {
                handleDMEvent(event: barEvent, oldEntity: oldEntity)
            }
        case .giftWrap:
            if let giftEvent = event as? GiftWrapEvent {
                handleGMEvent(event: giftEvent, oldEntity: oldEntity)
            }
        case .channelMessage:
            if let channelEvent = event as? MessageEventOfChannel {
                handleChannelEvent(event: channelEvent, oldEntity: oldEntity)
            }
        default:
            break
        }
    }

    func handleDMEvent(event: MessageEventOfDM, oldEntity: MessageEntity) {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return
        }
        guard let plaintext = try? event.decryptedContent(using: keyPair) else {
            return
        }
        var extra = oldEntity.extra
        extra?.eventIntegrity = true
        try? MessageOpr.shared.updatePlaintext(id: event.id, plaintext: plaintext)
        try? MessageOpr.shared.updateExtra(id: event.id, extra: extra, needNotification: true)
    }

    func handleGMEvent(event: GiftWrapEvent, oldEntity: MessageEntity) {
        guard let rumor = GiftWrapEventHandler.unwrapEvent(event),
              let gmEvent = GiftWrapEventHandler.parseToGroupMessageEvent(rumor) else {
            return
        }
        let plaintext = gmEvent.content
        var extra = oldEntity.extra
        extra?.eventIntegrity = true
        try? MessageOpr.shared.updatePlaintext(id: gmEvent.id, plaintext: plaintext)
        try? MessageOpr.shared.updateExtra(id: gmEvent.id, extra: extra, needNotification: true)
    }

    func handleChannelEvent(event: MessageEventOfChannel, oldEntity: MessageEntity) {
        // Channel message content is plaintext; after fetching the full event, write the body and integrity flag back directly.
        var extra = oldEntity.extra
        extra?.eventIntegrity = true
        try? MessageOpr.shared.updatePlaintext(id: event.id, plaintext: event.content)
        try? MessageOpr.shared.updateExtra(id: event.id, extra: extra, needNotification: true)
    }
}
