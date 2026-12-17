//
//  ChatOperator.swift
//  MOSS
//

import MossClientDB
import MossClientRelay
import Foundation
import MossNostrKit

extension Notification.Name {
    /// Clear chat history Notification
    /// - object: chat id
    static var chatDidClearHistory = Notification.Name("chatDidClearHistory")
}

/// Chat list operations
class ChatOperator {
    private var keyPair: KeyPair

    private var chatOpr: ChatOpr {
        return ChatOpr.shared
    }

    private var chatMetadataOpr: ChatMetadataOpr {
        return ChatMetadataOpr.shared
    }

    private var sendChatExtAttr: SendChatExtAttr

    init(keyPair: KeyPair) {
        self.keyPair = keyPair
        self.sendChatExtAttr = SendChatExtAttr(keyPair: keyPair)
    }

    /// Pin
    func sticky(id: String, isSticky: Bool) {
        try? chatOpr.update(id: id, isSticky: isSticky)
        sendChatExtAttr.sendEvent(recipient: id, isSticky: isSticky)
    }

    /// Mute
    func mute(id: String, isMute: Bool) {
        try? chatOpr.update(id: id, isMute: isMute)
        sendChatExtAttr.sendEvent(recipient: id, isMute: isMute)
        // Sync mute settings to service
        PushService.upsertMute(keyPair: keyPair, chatId: id, chatType: .dm, isMute: isMute)
        // Sync mute settings to Extension
        extensionService.updateExtensionChat(key: id, isMute: isMute)
    }

    /// Remove chat all message
    func clearChatHistory(id: String) {
        // When clearing chat history, set the draft time to the max of the last message time and the draft time
        if let lastMsg = MessageOpr.shared.getUndeletedLastMsg(chatId: id),
           let chatEntity = chatOpr.find(id: id) {
            let maxTime = max(chatEntity.draftUpdateAt ?? 0, lastMsg.createdAt)
            try? chatOpr.updateDraft(id: id, draftUpdateAt: maxTime)
        }
        let time = Int64(Date().currentTimestamp)
        try? chatOpr.update(id: id, isHide: false, deletedMsgAt: time)
        // Delete indexed messages
        try? MessageFTSOpr.shared.delete(chatId: id, deletedMsgAt: time)
        sendChatExtAttr.sendEvent(recipient: id, isHide: false, deletedMsgAt: time)
        // Send notification to clear chat history
        NotificationCenter.default.post(name: .chatDidClearHistory, object: id)
    }

    /// Delete; afterwards message queries are limited by deletedMsgAt
    func delete(id: String, chatType: ChatType) {
        switch chatType {
        case .group:
            deleteGroup(id: id)
        case .channel:
            deleteChannel(id: id)
        case .dm, .team:
            deleteCommon(id: id)
        }
    }

    /// Delete a DM or other generic conversation: isHide=true, deletedMsgAt=now
    private func deleteCommon(id: String) {
        let time = Int64(Date().currentTimestamp)
        try? chatOpr.update(id: id, isHide: true, deletedMsgAt: time)
        // Delete indexed messages
        try? MessageFTSOpr.shared.delete(chatId: id, deletedMsgAt: time)
        sendChatExtAttr.sendEvent(recipient: id, isHide: true, deletedMsgAt: time)
    }

    /// Delete a channel conversation
    /// If the user is not in the channel: saveToContacts=false, chatting=false, and delete the channel name index so the channel is not searchable
    private func deleteChannel(id: String) {
        let isInChannel = ChannelMemberOpr.shared.findSelf(channelId: id) != nil
        let saveToContacts: Bool? = isInChannel ? nil : false
        let chatting = isInChannel

        let time = Int64(Date().currentTimestamp)
        try? chatOpr.update(id: id, isHide: true, deletedMsgAt: time, chatting: isInChannel)
        sendChatExtAttr.sendEvent(recipient: id, isHide: true, deletedMsgAt: time, saveToContacts: saveToContacts, chatting: chatting)

        try? MessageFTSOpr.shared.delete(chatId: id, deletedMsgAt: time)
        if !chatting {
            try? ChannelNameFTSOpr.shared.delete(id: id)
        }
    }

    /// Delete a group conversation: isHide=true, deletedMsgAt=now
    /// Additionally, if the user is not in the group: saveToContacts=false, chatting=false, and delete the group name index so the group is not searchable
    private func deleteGroup(id: String) {
        // Whether the user is a member
        let isInGroup = GroupMemberOpr.shared.findSelf(groupId: id) != nil
        // If not in the group, set saveToContacts=false; if still in the group, leave saveToContacts unchanged
        let saveToContacts: Bool? = isInGroup ? nil : false
        let chatting = isInGroup

        let time = Int64(Date().currentTimestamp)
        try? chatOpr.update(id: id, isHide: true, deletedMsgAt: time, chatting: isInGroup)
        // Update contact ext attr: isHide=true, deletedMsgAt=time, saveToContacts=false (if not in the group), chatting=false (if not in the group)
        sendChatExtAttr.sendEvent(recipient: id, isHide: true, deletedMsgAt: time, saveToContacts: saveToContacts, chatting: chatting)

        // Delete indexed messages
        try? MessageFTSOpr.shared.delete(chatId: id, deletedMsgAt: time)
        if !chatting {
            // If not in the group, also delete the group name index so the group is not searchable
            try? GroupNameFTSOpr.shared.delete(id: id)
        }
    }

    /// Mark as read or unread
    /// 1. chat badgeCount = 0, read->unread, set badge count 1
    /// 2. chat badgeCount = 1, unread->read, set badge count 0
    func read(id: String, badgeCount: Int) {
        let chatEntity = chatOpr.find(id: id)
        var lastReadedAt = Int64(Date().currentTimestamp)
        if badgeCount == 0 {
            if let lastMsg = MessageOpr.shared.getLastReceivedMsg(chatId: id) {
                lastReadedAt = lastMsg.createdAt - 1
            }
        }
        let unreadCount = chatEntity?.type == .channel ? (badgeCount == 0 ? 1 : 0) : nil
        try? chatOpr.update(id: id, lastReadedAt: lastReadedAt, unreadCount: unreadCount)
        sendChatExtAttr.sendEvent(recipient: id, lastReadedAt: lastReadedAt)
    }

    /// Hide
    func hide(id: String) {
        try? chatOpr.update(id: id, isHide: true)
        sendChatExtAttr.sendEvent(recipient: id, isHide: true)
    }

    /// Cancel hide
    /// - Parameter id: chat id
    func unHide(id: String) {
        guard let chatEntity = ChatOpr.shared.find(id: id) else {
            return
        }
        let lastReadAt = chatEntity.lastReadedAt
        // User last msg update readAt
        let lastMsg = MessageOpr.shared.getLastReceivedMsg(chatId: id)
        let readedAt = lastMsg?.createdAt ?? 0
        let isHide: Bool? = chatEntity.isHide ? false : nil
        if readedAt > lastReadAt || isHide != nil {
            try? chatOpr.update(id: id, isHide: isHide, lastReadedAt: readedAt, unreadCount: 0)
            sendChatExtAttr.sendEvent(recipient: id, isHide: isHide, lastReadedAt: readedAt)
        }
    }

    /// Update chat last readAt time
    func updateLastReadAt(id: String) {
        guard let chatEntity = ChatOpr.shared.find(id: id) else {
            return
        }
        let lastReadAt = chatEntity.lastReadedAt
        // User last msg update readAt
        let lastMsg = MessageOpr.shared.getLastReceivedMsg(chatId: id)
        let readedAt = lastMsg?.createdAt ?? 0
        // Update db, and refresh chat list by update lastReaedAt
        try? chatOpr.update(id: id, lastReadedAt: max(readedAt, lastReadAt), unreadCount: 0)
        if readedAt > lastReadAt {
            sendChatExtAttr.sendEvent(recipient: id, lastReadedAt: readedAt)
        }
    }
}
