//
//  ChannelService+UnreadFallback.swift
//  MOSS
//

import MossClientDB

extension ChannelService {
    struct UnreadFallbackCleanupSnapshot {
        let chatId: String
        let chatUnreadCount: Int
        let messageUnreadCount: Int
    }

    // MARK: - Unread Fallback

    /// Merge channel unread fallback cleanup requests via debounce; for the same chatId, keep the last snapshot.
    func scheduleUnreadFallbackCleanup(
        chatId: String,
        chatUnreadCount: Int,
        messageUnreadCount: Int
    ) {
        guard chatUnreadCount > 0 else {
            return
        }

        unreadFallbackCleanupQueue.async { [weak self] in
            guard let self else { return }
            let snapshot = UnreadFallbackCleanupSnapshot(
                chatId: chatId,
                chatUnreadCount: chatUnreadCount,
                messageUnreadCount: messageUnreadCount
            )
            unreadFallbackCleanupSnapshots[chatId] = snapshot
            unreadFallbackCleanupDebouncer.debounce { [weak self] in
                self?.flushUnreadFallbackCleanup()
            }
        }
    }

    private func flushUnreadFallbackCleanup() {
        unreadFallbackCleanupQueue.async { [weak self] in
            guard let self else { return }
            let snapshots = Array(unreadFallbackCleanupSnapshots.values)
            unreadFallbackCleanupSnapshots.removeAll()

            snapshots.forEach { snapshot in
                guard snapshot.chatUnreadCount > 0,
                      snapshot.messageUnreadCount >= snapshot.chatUnreadCount else {
                    return
                }
                try? ChatOpr.shared.resetUnreadCountIfCurrent(
                    id: snapshot.chatId,
                    expectedUnreadCount: snapshot.chatUnreadCount
                )
            }
        }
    }
}
