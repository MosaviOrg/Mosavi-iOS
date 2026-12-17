//
//  ChatMsgSendService+SpecialMsg.swift
//  MOSS
//

import MossClientDB
import Foundation

extension ChatMsgSendService {

    /// Blocked by the peer: mark the message as failed and insert a block notice message
    func handleBlockedRelationship(msgEntity: MessageEntity, chatType: ChatType) {
        updateToFailed(msgEntity: msgEntity)
        insertBlockedHintMsg(msgEntity: msgEntity, chatType: chatType)
    }

    /// Deleted by the peer: mark the message as failed and insert a delete notice message
    func handleDeletedRelationship(msgEntity: MessageEntity, chatType: ChatType) {
        updateToFailed(msgEntity: msgEntity)
        insertDeletedHintMsg(msgEntity: msgEntity, chatType: chatType)
    }

    /// Updates the status of the saved pending message to failed
    private func updateToFailed(msgEntity: MessageEntity) {
        // Delay 100ms to wait for the newly inserted message to be saved and propagated to the data source
        // Otherwise the failed message may not be found in the data source, causing the refresh to fail
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
            try? self?.messageOpr.updateState(id: msgEntity.id, state: .failed)
        }
    }

    /// Adds a block notice message
    private func insertBlockedHintMsg(msgEntity: MessageEntity, chatType: ChatType) {
        // Group chats have no block-contact feature
        if chatType == .group {
            return
        }
        try? messageOpr.insert(
            chatId: msgEntity.chatId,
            plaintext: "chat_single_content_blocked_inform".localized,
            author: myPubkey,
            recipient: msgEntity.chatId,
            createdAt: msgEntity.createdAt + 1,
            kind: .directMessage,
            type: .blockedHint,
            isUpdateChat: true
        )
    }

    /// Adds a delete notice message
    private func insertDeletedHintMsg(msgEntity: MessageEntity, chatType: ChatType) {
        // Group chats have no delete-contact feature
        if chatType == .group {
            return
        }
        try? messageOpr.insert(
            chatId: msgEntity.chatId,
            plaintext: "chat_single_content_deleted_inform".localized,
            author: myPubkey,
            recipient: msgEntity.chatId,
            createdAt: msgEntity.createdAt + 1,
            kind: .directMessage,
            type: .deletedHint,
            isUpdateChat: true
        )
    }
}
