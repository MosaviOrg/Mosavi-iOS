//
//  ChatMsgOperator.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossClientRelay
import Foundation
import MossKit
import MossNostrKit
import MossClientNet

class ChatMsgOperator {
    let chatId: String
    let chatType: ChatType

    private var messageOpr = MessageOpr.shared

    private var keyPair: KeyPair

    private weak var chatMsgSender: ChatMsgSender?

    let debouncer = Debouncer(interval: 0.5)

    init(chatId: String, chatType: ChatType, keyPair: KeyPair, chatMsgSender: ChatMsgSender? = nil) {
        self.chatId = chatId
        self.chatType = chatType
        self.keyPair = keyPair
        self.sendDeletionEvent = SendDeletionEvent(keyPair: keyPair)
        self.chatMsgSender = chatMsgSender
    }

    // MARK: - Public

    /// Updates the draft
    func updateDraft(draftData: Data?) {
        let chatid = self.chatId
        debouncer.debounce {
            try? ChatOpr.shared.updateDraft(id: chatid, draftData: draftData)
        }
    }

    func updateVoiceShown(isVoiceShown: Bool) {
        ChatOpr.shared.updateVoiceShown(id: chatId, isVoiceShown: isVoiceShown)
    }

    /// Resends a failed message
    func retry(id: String) {
        // Query data from the database
        // For messages with files, the upload may have succeeded while the send failed
        // These messages do not need the file re-uploaded, only resent
        guard let msgEntity = messageOpr.find(id: id) else {
            return
        }
        Task {
            do {
                try await chatMsgSender?.retryMsg(msgEntity)
            } catch {
                ChatELog("message retry id \(id), error \(error)")
            }
        }
    }

    /// Recalls a message
    private let sendDeletionEvent: SendDeletionEvent
    func recall(id: String) {
        guard NetworkTool.isReachability(showToast: true) else {
            return
        }
        var recallID = id
        // When sending media, the id passed here may be a temp msg id
        // Look up the realID via the mapping table and recall with the new id
        if let realID = msgSendService?.mediaMsgIDMapping[id] {
            recallID = realID
        } else {
            // mediaMsgIDMapping has no realID: the message is a text message or a media message before upload completes
            // The message is pending, so delete it directly
            let msgEntity = messageOpr.find(id: id)
            if msgEntity?.state == .pending {
                ChatILog("recall id \(id) pending msg delete.")
                delete(id: id, state: .pending)
                MSAlert.showToast(title: "message_unsent_recall_toast".localized)
                return
            }
        }
        ChatILog("recall id \(id), recall id \(recallID)")
        Task {
            // Send kind 5
            do {
                switch chatType {
                case .dm:
                    try await recallDm(id: recallID)
                case .channel:
                    try await recallChannel(id: recallID)
                case .group:
                    try await recallGm(id: recallID)
                case .team:
                    break
                }
            } catch {
                await MainActor.run {
                    error.showApiErrorToast()
                }
                ChatELog("recall id \(id), recall id \(recallID) error \(error)")
            }
        }
    }
    /// Deletes a message
    func delete(id: String, state: MessageSendStatus? = nil) {
        switch state {
        case .pending, .failed:
            // Delete the temporary message
            messageOpr.delete(id: id, tempMsg: true)
        default:
            messageOpr.delete(id: id)
        }
    }

    func updateVoicePlayed(id: String, chatId: String) {
        try? messageOpr.updateAudioToPlayed(id: id, chatId: chatId)
    }

    // MARK: - Private

    /// Recalls a DM message
    private func recallDm(id: String) async throws {
        let messageEntity = messageOpr.find(id: id)
        // Send kind 5
        try await sendDeletionEvent.sendEventAsync(ids: [id], to: chatId)
        // Set the message type to recall
        try? messageOpr.recall(id: id, chatId: chatId)
        PushService.sendDMRecallNotification(keyPair: keyPair, chatId: chatId, eventId: id, eventKind: messageEntity?.kind)
    }

    /// Recalls a channel message
    private func recallChannel(id: String) async throws {
        let messageEntity = messageOpr.find(id: id)
        // A channel message is itself a public channel event, so recalling only needs to delete the original event id.
        try await sendDeletionEvent.sendEventAsync(ids: [id], to: chatId)
        try? messageOpr.recall(id: id, chatId: chatId)

        let selfMemberEntity = ChannelMemberOpr.shared.findSelf(channelId: chatId)
        let selfUserName = AccountServiceInstance()?.userAccount?.metadata?.userName
        let selfName = (selfMemberEntity?.alias ?? selfUserName) ?? ""
        PushService.sendChannelRecallNotification(
            keyPair: keyPair,
            eventId: id,
            eventKind: messageEntity?.kind,
            chatId: chatId,
            userName: selfName
        )
    }

    /// Recalls a group message
    private func recallGm(id rumorId: String) async throws {
        let messageEntity = messageOpr.find(id: rumorId)
        // Look up the giftWrapId by rumorId
        guard let giftWrapRecord = GiftWrapRecordOpr.shared.find(rumorId: rumorId) else {
            ChatELog("recallGm rumorId: \(rumorId) giftWrapRecord not found")
            return
        }
        guard let senderKeyPair = KeyPair(privateKeyHex: giftWrapRecord.wrapperPrivateKey) else {
            ChatELog("recallGm rumorId: \(rumorId) wrapperPrivateKey invalid")
            return
        }
        let genkey = try GroupHelper.getNewestGenkey(chatId)
        // Send kind 5
        let sendDeletionEventForGm = SendDeletionEvent(keyPair: senderKeyPair)
        // Both rumorId and giftWrapId must be sent
        // rumorId is used to delete the local message and must come first
        // giftWrapId is used to delete the message on the relay
        try await sendDeletionEventForGm.sendEventAsync(ids: [rumorId, giftWrapRecord.giftWrapId], to: genkey.publicKeyHex)
        // Set the message type to recall
        try? messageOpr.recall(id: rumorId, chatId: chatId)

        let groupEntity = GroupMetadataOpr.shared.find(id: chatId)
        let selfMemberEntity = GroupMemberOpr.shared.findSelf(groupId: chatId)
        let selfUserName = AccountServiceInstance()?.userAccount?.metadata?.userName
        let selfName = (selfMemberEntity?.alias ?? selfUserName) ?? ""

        PushService.sendGroupRecallNotification(
            keyPair: keyPair,
            eventId: giftWrapRecord.giftWrapId,
            eventKind: messageEntity?.kind,
            chatId: chatId,
            groupName: groupEntity?.name ?? "",
            userName: selfName
        )
    }
}
