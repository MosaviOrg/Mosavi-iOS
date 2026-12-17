//
//  ChatMsgSendService.swift
//  MOSS
//

import MossClientDB
import MossClientRelay
import Foundation
import MossNostrKit

var msgSendService: ChatMsgSendService? {
    return ChatMsgSendService.instance
}

/// Manages message sending progress
/// Image, video and voice messages must be uploaded to the server before sending; call sendWithMedia
class ChatMsgSendService {

    /// When sending a media message, a temporary message is generated first; the real message is generated after the upload completes
    /// Old-to-new id mapping, used to find the new message when handling the old one
    var mediaMsgIDMapping: [String: String] = [:]

    private(set) var keypair: KeyPair
    private(set) var dmSender: SendDirectMessage
    private(set) var channelSender: SendChannelMessage
    private(set) var groupSender: SendGroupMessage
    var myPubkey: String {
        keypair.publicKeyHex
    }

    var messageOpr: MessageOpr {
        return MessageOpr.shared
    }

    // MARK: - Init
    private static var _instance: ChatMsgSendService?
    fileprivate static var instance: ChatMsgSendService? {
        if _instance == nil {
            _instance = ChatMsgSendService()
        }
        return _instance
    }

    init?() {
        if let keypair = AccountServiceInstance()?.keyPair {
            self.keypair = keypair
            dmSender = SendDirectMessage(keyPair: keypair)
            channelSender = SendChannelMessage(keyPair: keypair)
            groupSender = SendGroupMessage(keyPair: keypair)
            addObserver()
        } else {
            return nil
        }
    }

    // MARK: - Public

    public class func clearService() {
        _instance?.cancelAllTasks()
        _instance = nil
    }

    /// Sends a DM to the relay
    public func execSendMsg(
        event: MessageEvent,
        msgEntity: MessageEntity
    ) {
        let chatType = MessageEntity.getChatType(msgEntity.kind)

        let task = Task {
            do {
                // For DM messages, the user relationship must be checked
                if chatType == .dm {
                    // Check the user relationship before sending
                    try checkRelationship(msgEntity.chatId)
                    // During sending, it is handled by the notification observer
                }

                switch msgEntity.type {
                case .image, .video, .voice, .file:
                    try await sendWithMedia(event: event, msgEntity: msgEntity, chatType: chatType)
                default:
                    await sendPlainTextEvent(event: event, messageEntity: msgEntity, chatType: chatType)
                }
            } catch let error as ChatMsgSendSerivceError {
                ChatELog("ChatMsgSendService.execSendMsg failed msg: \(msgEntity.description), error: \(error)")
                // Explicitly thrown error
                // Send failed: update the database status to failed
                try? messageOpr.updateState(id: msgEntity.id, chatId: msgEntity.chatId, state: .failed)
            } catch {
                ChatELog("ChatMsgSendService.execSendMsg failed msg: \(msgEntity.description), error: \(error)")
                // For DM messages, the user relationship must be checked
                if chatType == .dm {
                    // Check whether blocked or deleted
                    let relationship = getRelationship(msgEntity.chatId)
                    if relationship.contains(.blockedFromOther) {
                        // Blocked by the peer
                        handleBlockedRelationship(msgEntity: msgEntity, chatType: chatType)
                    } else if relationship.contains(.deletedFromOther) {
                        // Deleted by the peer
                        handleDeletedRelationship(msgEntity: msgEntity, chatType: chatType)
                    }
                }

                // This is also reached when the user deletes the message mid-send
                // By this point the message has already been deleted from the database, so cancelling the task is enough,
                // but since we got here, the task has already been cancelled,
                // so no further handling is needed for the deletion
            }
        }

        addTask(chatId: msgEntity.chatId, eventId: event.id, task: task)
    }

    /// Sends a message without a file: sent directly, no file upload and no new event
    /// The event does not need to be saved when sent; the database already has it
    /// When this runs for a media message, messageEntity.id no longer exists in the database
    /// It has been replaced by the new event.id
    func sendPlainTextEvent(
        event: MessageEvent,
        messageEntity: MessageEntity,
        chatType: ChatType
    ) async {
        do {
            // originalEvent must be a complete NostrEvent
            // For a DM, the current event is already a complete NostrEvent
            // For a group, the current event is a rumorEvent without a sig, so use the event returned after the message is sent
            var originalEvent: NostrEvent = event
            switch chatType {
            case .dm:
                // dm msg, event is DirectMessageEvent
                if let e = event as? MessageEventOfDM {
                    try await dmSender.sendWithAsync(event: e)
                } else {
                    throw ChatMsgSendSerivceError.invalidEvent
                }
            case .channel:
                if let e = event as? MessageEventOfChannel {
                    try await channelSender.sendWithAsync(event: e)
                } else {
                    throw ChatMsgSendSerivceError.invalidEvent
                }
            case .group:
                // group msg, event is RumorEvent
                if let e = event as? MessageEventOfGroup, let randomKeypair = KeyPair() {
                    let giftWrapEvent = try groupSender.generateEvent(rumor: e, randomKeypair: randomKeypair)
                    originalEvent = giftWrapEvent
                    // Record giftWrap related info
                    try GiftWrapRecordOpr.shared.insert(rumorId: e.id, giftWrapId: originalEvent.id, wrapperPrivateKey: randomKeypair.privateKeyHex)
                    try await groupSender.sendWithAsync(event: giftWrapEvent)
                } else {
                    throw ChatMsgSendSerivceError.invalidEvent
                }
            case .team:
                break
            }
            // Message sent: update the database status to success
            ChatILog("ChatMsgSendService sendPlainTextEvent success id: \(event.id), chatId: \(messageEntity.chatId)")
            try? messageOpr.updateState(id: event.id, chatId: messageEntity.chatId, state: .success)
            // send message send success notification
            NotificationCenter.default.post(name: .chatMessageDidSend, object: event.id)
            // Send push notification
            sendPushNotification(originalEvent: originalEvent, messageEntity: messageEntity, chatType: chatType)
            sendBurnAfterReadMessage(messageID: event.id, messageEntity: messageEntity)
        } catch {
            ChatELog(
                "ChatMsgSendService sendPlainTextEvent failed eventId: \(event.id), kind: \(event.kind.rawValue), error: \(error)"
            )
            // Send failed: update the database status to failed
            // Handled separately on failure,
            // because by this point messageEntity.id no longer exists in the database
            // and the new event.id is used instead
            try? messageOpr.updateState(id: event.id, chatId: messageEntity.chatId, state: .failed)
        }
    }
}
