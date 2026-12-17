//
//  ChatModel+ChatList.swift
//  MOSS
//

import MossClientDB

extension ChatModel {
    struct LastMsgSnapshot {
        let lastMessage: MessageEntity?
        let lastUserName: String?
        let messageUnreadCount: Int
        let lastMsgType: LastMsgType
        let lastReadedAt: Int64
        let deletedMsgAt: Int64
        let draftUpdateAt: Int64?
    }

    // MARK: - Unread

    /// Unread count used for the final display and aggregation in the chat list.
    var badgeCount: Int {
        switch chatType {
        case .channel:
            return max(channelUnreadCount, messageUnreadCount)
        default:
            return messageUnreadCount
        }
    }

    /// Whether to hide the red-dot count at the top-right of the chat avatar
    var hideBadgeCount: Bool {
        return isMute
    }

    // MARK: - Sort

    /// Used for chat list sorting; the later of the draft time and lastMsg time.
    /// If there are no messages and the chat is a group or channel, the chat creation time is used.
    var chatTime: Int64 {
        let draftTime = draftUpdateAt ?? 0
        let messageTime = max(draftTime, lastMessageAt)
        if messageTime == 0, chatType == .group || chatType == .channel {
            return max(messageTime, createdAt)
        }
        return messageTime
    }

    // MARK: - Summary

    func applyChatListMessageSummary(_ summary: ChatListMessageSummary) {
        lastMessageID = summary.lastMessageID
        lastMessageAt = summary.lastMessageAt
        messageUnreadCount = summary.unreadCount
    }

    // MARK: - Snapshot

    func makeLastMsgSnapshot() -> LastMsgSnapshot {
        return LastMsgSnapshot(
            lastMessage: lastMessage,
            lastUserName: lastUserName,
            messageUnreadCount: messageUnreadCount,
            lastMsgType: lastMsgType,
            lastReadedAt: lastReadedAt,
            deletedMsgAt: deletedMsgAt,
            draftUpdateAt: draftUpdateAt
        )
    }

    func canApplyLastMsgSnapshot(_ snapshot: LastMsgSnapshot) -> Bool {
        return snapshot.lastMessage?.id == lastMessageID &&
            (snapshot.lastMessage?.createdAt ?? 0) == lastMessageAt &&
            snapshot.messageUnreadCount == messageUnreadCount &&
            snapshot.lastReadedAt == lastReadedAt &&
            snapshot.deletedMsgAt == deletedMsgAt &&
            snapshot.draftUpdateAt == draftUpdateAt
    }

    func applyLastMsgSnapshot(_ snapshot: LastMsgSnapshot) {
        lastMessage = snapshot.lastMessage
        lastMessageID = snapshot.lastMessage?.id
        lastUserName = snapshot.lastUserName
        lastMsgType = snapshot.lastMsgType
        isLastMsgLoaded = true
    }
}
