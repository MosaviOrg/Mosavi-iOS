//
//  ChatModel+LastMsg.swift
//  MOSS
//

import MossClientDB
import MossClientRelay

extension ChatModel {
    func updateLastMsg() {
        switch chatType {
        case .dm:
            updateDMLastMsg()
        case .group:
            updateGroupLastMsg()
        case .channel:
            updateChannelLastMsg()
        case .team:
            updateTeamLastMsg()
        }

        updateLastUserName()
        addRefreshTimeForLastMsg()
        lastMessageID = lastMessage?.id
        lastMessageAt = lastMessage?.createdAt ?? 0
        isLastMsgLoaded = true
    }

    private func updateDMLastMsg() {
        lastMessage = MessageOpr.shared.getUndeletedLastMsg(chatId: chatID)
        let unreadInfo = MessageOpr.shared.getUnreadInfo(
            chatId: chatID,
            lastReadedAt: lastReadedAt,
            deletedMsgAt: deletedMsgAt
        )
        messageUnreadCount = unreadInfo.unreadNumber

        if let draftText, draftText.count > 0 {
            lastMsgType = .draft(text: draftText)
        } else {
            lastMsgType = .none
        }
    }

    private func updateGroupLastMsg() {
        //  Join request (group owner only) > Mention > group announcement > draft > []regular message update (including voice messages)
        lastMessage = MessageOpr.shared.getUndeletedLastMsg(chatId: chatID)
        let unreadInfo = MessageOpr.shared.getUnreadInfo(
            chatId: chatID,
            lastReadedAt: lastReadedAt,
            deletedMsgAt: deletedMsgAt
        )
        messageUnreadCount = unreadInfo.unreadNumber

        let groupEntity = GroupMetadataOpr.shared.find(id: chatID)

        // Unread join requests (shown to the group owner and admins only)
        let unread = groupService?.unreadJoinRequest(for: chatID, lastReadApplyAt: groupEntity?.lastReadApplyAt)
        if unread == true {
            lastMsgType = .joinRequest
            return
        }

        // Mentioned (@)
        if unreadInfo.mention {
            lastMsgType = .mention
            return
        }

        // Group announcement
        if let notice = groupEntity?.notice,
           let groupNotice = GroupNotice.decodeNotice(from: notice) {
            if let lastReadNoticeAt = groupEntity?.lastReadNoticeAt {
                if groupNotice.createdAt > lastReadNoticeAt {
                    lastMsgType = .notice
                    return
                }
            } else {
                // Show the announcement reminder by default when no read time is recorded
                lastMsgType = .notice
                return
            }
        }

        if let draftText, draftText.count > 0 {
            lastMsgType = .draft(text: draftText)
        } else {
            lastMsgType = .none
        }
    }

    private func updateTeamLastMsg() {
        lastMessage = MessageOpr.shared.getUndeletedLastMsg(chatId: chatID)
        let unreadInfo = MessageOpr.shared.getUnreadInfo(
            chatId: chatID,
            lastReadedAt: lastReadedAt,
            deletedMsgAt: deletedMsgAt
        )
        messageUnreadCount = unreadInfo.unreadNumber
        lastMsgType = .none
    }

    private func updateChannelLastMsg() {
        // Channel case: Mention > channel announcement > draft > regular message (channels have no transfer messages)
        lastMessage = MessageOpr.shared.getUndeletedLastMsg(chatId: chatID)
        let unreadInfo = MessageOpr.shared.getUnreadInfo(
            chatId: chatID,
            lastReadedAt: lastReadedAt,
            deletedMsgAt: deletedMsgAt
        )
        let chatUnreadCount = channelUnreadCount
        let messageUnreadCount = unreadInfo.unreadNumber
        self.messageUnreadCount = messageUnreadCount

        if chatUnreadCount > 0 {
            channelService?.scheduleUnreadFallbackCleanup(
                chatId: chatID,
                chatUnreadCount: chatUnreadCount,
                messageUnreadCount: messageUnreadCount
            )
        }

        // Mentioned (@)
        if unreadInfo.mention {
            lastMsgType = .mention
            return
        }

        let channelEntity = ChannelMetadataOpr.shared.find(id: chatID)
        if let notice = channelEntity?.notice,
           let channelNotice = GroupNotice.decodeNotice(from: notice) {
            if let lastReadNoticeAt = channelEntity?.lastReadNoticeAt {
                if channelNotice.createdAt > lastReadNoticeAt {
                    lastMsgType = .notice
                    return
                }
            } else {
                // Show the announcement reminder by default when no read time is recorded
                lastMsgType = .notice
                return
            }
        }

        if let draftText, draftText.count > 0 {
            lastMsgType = .draft(text: draftText)
        } else {
            lastMsgType = .none
        }
    }

    private func updateLastUserName() {
        switch chatType {
        case .dm:
            if let lastMsgPubkey = lastMessage?.pubkey,
               lastMsgPubkey != keyPair?.publicKeyHex {
                let lastUserEntity = UserMetadataOpr.shared.find(pubkey: lastMsgPubkey)
                lastUserName = lastUserEntity?.aliasUserName
            }
        case .group:
            if let lastMsgPubkey = lastMessage?.pubkey,
               lastMsgPubkey != keyPair?.publicKeyHex {
                let groupUserName = GroupMemberOpr.shared.findGroupUserName(groupId: chatID, pubkey: lastMsgPubkey)
                lastUserName = groupUserName
                enqueueLastUserMetadataFetch(pubkey: lastMsgPubkey)
            }
        case .channel:
            if let lastMsgPubkey = lastMessage?.pubkey,
               lastMsgPubkey != keyPair?.publicKeyHex {
                let channelUserName = ChannelMemberOpr.shared.findChannelUserNameForMessage(channelId: chatID, pubkey: lastMsgPubkey)
                lastUserName = channelUserName
                enqueueLastUserMetadataFetch(pubkey: lastMsgPubkey)
            }
        case .team:
            // Team chat with no last user name
            break
        }
    }

    private func enqueueLastUserMetadataFetch(pubkey: String) {
        let userEntity = UserMetadataOpr.shared.find(pubkey: pubkey)
        metadataFetchQueue.add(pubkey: pubkey, lastFetchAt: userEntity?.lastFetchAt)
    }

    /// If lastMsg has burnAt, add it to refreshTimes
    private func addRefreshTimeForLastMsg() {
        guard let lastMessage else { return }
        if let burnAt = lastMessage.burnAt, burnAt > 0 {
            BARService?.addRefreshTime(burnAt, for: chatID)
        } else {
            BARService?.clearRefreshTime(for: chatID)
        }
    }
}
