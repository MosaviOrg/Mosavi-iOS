//
//  ChatService+Channel.swift
//  MOSS
//

import Foundation
import MossNostrKit

extension ChatService {
    func pushChannelApplyOrMessage(
        channelId: String,
        onSuccess: (() -> Void)?,
        onFailure: (() -> Void)?
    ) {
        Task { @MainActor in
            channelService?.pushChannelApplyOrMessage(
                channelId: channelId,
                onSuccess: onSuccess,
                onFailure: onFailure
            )
        }
    }

    var channelNotificationBadgeCount: Int {
        return channelService?.dbCoordinator.notificationInfo?.unreadCount ?? 0
    }

    func enterChannelNotificationPage() {
        let channelNotificationVC = ChannelNotificationListViewController()
        topNavigationController?.pushViewController(channelNotificationVC, animated: true)
    }

    func runChannelAwakenTask() async throws {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return
        }
        let task = ChannelMyListSyncTask(keyPair: keyPair)
        try await task.execute()
    }

    func runChannelMessageSyncTask() async throws {
        // so that both calls use the same service
        let channelService = channelService
        defer {
            // The full message event does not block later tasks in the Awaken phase.
            Task {
                do {
                    try await channelService?.syncJoinedChannelMessageEvents()
                } catch {
                    ChatELog("ChatService runChannelMessageSyncTask event sync error: \(error)")
                }
            }
        }
        try await channelService?.syncChannelLatestMessagesAndUnreadCounts()
    }

    func runChannelHistoryTask(keyPair: KeyPair) async throws {
        let task = ChannelMyListSyncTask(keyPair: keyPair)
        try await task.execute()
    }
}
