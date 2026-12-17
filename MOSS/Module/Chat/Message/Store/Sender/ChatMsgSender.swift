//
//  ChatMessageSender.swift
//  MOSS
//

import MossClientDB
import MossClientRelay
import Foundation
import MossNostrKit

/// Sends all types of chat messages
class ChatMsgSender {
    let chatId: String
    let chatType: ChatType
    let keypair: KeyPair

    private let messageOpr = MessageOpr.shared
    private let dmSender: SendDirectMessage
    private let channelSender: SendChannelMessage
    private let groupSender: SendGroupMessage

    init(chatId: String, chatType: ChatType, keyPair: KeyPair) {
        self.chatId = chatId
        self.chatType = chatType
        self.keypair = keyPair
        self.dmSender = SendDirectMessage(keyPair: keyPair)
        self.channelSender = SendChannelMessage(keyPair: keyPair)
        self.groupSender = SendGroupMessage(keyPair: keyPair)
    }

    // MARK: - Send

    /// Resends a message when retrying
    @discardableResult
    func retryMsg(_ msg: MessageEntity) async throws -> MessageEntity {
        ChatILog("retryMsg chatId: \(msg.chatId), chatType: \(msg.chatType), msgId: \(msg.id)")
        try? messageOpr.updateState(id: msg.id, chatId: msg.chatId, state: .pending)
        var fetchId = msg.id
        switch msg.chatType {
        case .dm:
            fetchId = msg.id
        case .channel:
            break
        case .group:
            // For group messages this must be the giftWrap id
            if let giftwrapRecord = GiftWrapRecordOpr.shared.find(rumorId: msg.id) {
                fetchId = giftwrapRecord.giftWrapId
            }
        case .team:
            throw ChatMsgSendSerivceError.invalidChat
        }

        var events: [NostrEvent] = []
        do {
            // Query the relay for the message matching fetchId
            let fetcher = EventsFetcher()
            events = try await fetcher.fetchAsync(filters: [
                Filter(ids: [fetchId])
            ])
        } catch {
            // Do not resend if the relay fetch fails, as it is most likely a network issue
            ChatELog("retryMsg fetch failed, fetchId: \(fetchId), error: \(error)")
            try? messageOpr.updateState(id: msg.id, chatId: msg.chatId, state: .failed)
            return msg
        }
        // If the relay already has the data, the message was sent successfully
        if events.count > 0 {
            try? messageOpr.updateState(id: msg.id, chatId: msg.chatId, state: .success)
            return msg
        } else {
            // Otherwise, resend
            // Delete the old message
            messageOpr.delete(id: msg.id, tempMsg: true)

            // Send a new message
            let params = SendMsgParams(msgEntity: msg)

            return try sendMsg(params: params)
        }
    }

    // MARK: - Private

    /// Send a message
    internal func sendMsg(params: SendMsgParams) throws -> MessageEntity {
        switch chatType {
        case .dm:
            return try sendDm(params: params)
        case .channel:
            return try sendChannelMsg(params: params)
        case .group:
            return try sendGroupMsg(params: params)
        case .team:
            throw ChatMsgSendSerivceError.invalidChat
        }
    }

    /// Sends a DM
    private func sendDm(params: SendMsgParams) throws -> MessageEntity {
        // Create a temporary message and save it to the database
        let event: MessageEventOfDM = try dmSender.generateEvent(
            recipient: chatId,
            plaintext: params.plaintext,
            messageType: params.messageType,
            quote: params.quote,
            tagExtra: params.tagExtra
        )
        ChatILog("sendDm chatId: \(chatId), event id: \(event.id)")
        // The DM event saved to the database needs the filename in tagExtra decrypted first
        let eventWithDecryptedTagExtra = event.copy()
        let messageEventHandler = MessageEventHandler(keyPair: keypair)
        let handleResult = try messageEventHandler.processMessageEvent(event: eventWithDecryptedTagExtra, extra: params.extra, from: .sendEvent)

        // Save the temporary message with status pending
        let msgEntity = try messageOpr.upsert(
            event: eventWithDecryptedTagExtra,
            plaintext: handleResult.plaintext,
            messageState: .pending,
            extra: handleResult.extra
        )

        // Send the message asynchronously
        Task {
            msgSendService?.execSendMsg(
                event: event,
                msgEntity: msgEntity
            )
        }

        // Return the temporary message
        return msgEntity
    }

    /// Sends a channel message
    private func sendChannelMsg(params: SendMsgParams) throws -> MessageEntity {
        let event = try channelSender.generateEvent(
            channelId: chatId,
            content: params.plaintext,
            messageType: params.messageType,
            quote: params.quote,
            tagExtra: params.tagExtra
        )
        ChatILog("sendChannelMsg chatId: \(chatId), event id: \(event.id)")

        let messageEventHandler = MessageEventHandler(keyPair: keypair)
        let handleResult = try messageEventHandler.processMessageEvent(
            event: event,
            extra: params.extra,
            from: .sendEvent
        )

        // Save the temporary message with status pending
        let msgEntity = try messageOpr.upsert(
            event: event,
            plaintext: handleResult.plaintext,
            messageState: .pending,
            extra: handleResult.extra
        )

        // Send the message asynchronously
        Task {
            msgSendService?.execSendMsg(
                event: event,
                msgEntity: msgEntity
            )
        }

        return msgEntity
    }

    private func sendGroupMsg(params: SendMsgParams) throws -> MessageEntity {
        let genkey = try GroupHelper.getNewestGenkey(chatId)
        // Create a temporary message and save it to the database
        // What is saved to the database must be the rumor content
        let rumor = try groupSender.generateRumor(
            groupId: chatId,
            genPubkey: genkey.publicKeyHex,
            plaintext: params.plaintext,
            messageType: params.messageType,
            quote: params.quote,
            tagExtra: params.tagExtra
        )
        ChatILog("sendGroupMsg chatId: \(chatId), rumor id: \(rumor.id)")

        // Save the temporary message with status pending
        let msgEntity = try messageOpr.upsert(
            event: rumor,
            plaintext: params.plaintext,
            messageState: .pending,
            extra: params.extra
        )

        // Send the message asynchronously
        Task {
            msgSendService?.execSendMsg(
                event: rumor,
                msgEntity: msgEntity
            )
        }

        // Return the temporary message
        return msgEntity
    }
}
