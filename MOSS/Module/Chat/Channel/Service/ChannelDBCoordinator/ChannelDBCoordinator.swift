//
//  ChannelDBCoordinator.swift
//  MOSS
//

import MossClientDB
import Foundation
import MossKit
import MossNostrKit

extension SettingsEntityName {
    static var channelNotificationInfo = registerName("channelNotificationInfo")
}

/// Responsible for channel-related database coordination
/// Persisting data returned by channel-related APIs should be consolidated here
final class ChannelDBCoordinator {
    let userKeyPair: KeyPair
    var ownerTransferData: ChannelOwnerTransferData = [:]
    var notificationInfo: ChannelNotificationInfo?

    init(keyPair: KeyPair) {
        self.userKeyPair = keyPair
        loadOwnerTransferData()
        loadNotificationInfo()
    }

    // MARK: - Operator

    var channelMetadataOpr: ChannelMetadataOpr { ChannelMetadataOpr.shared }
    var channelMemberOpr: ChannelMemberOpr { ChannelMemberOpr.shared }

    func handleWebSocketConnected() {
        // After the wss connects, the server pushes the full transfer state once, so clear the local cache first.
        clearOwnerTransferDB()
    }

    // MARK: - Notification

    func loadNotificationInfo() {
        let info: ChannelNotificationInfo? = SettingsOpr.shared.findByName(name: .channelNotificationInfo)
        notificationInfo = info
    }

    func saveNotificationInfo() {
        try? SettingsOpr.shared.upsert(name: .channelNotificationInfo, value: notificationInfo)
        let unreadCount = notificationInfo?.unreadCount ?? 0
        let userInfo: [String: Any] = ["unread_count": unreadCount]
        NotificationCenter.default.post(name: .channelNotificationDidChanged, object: nil, userInfo: userInfo)
    }

    func updateNotificationInfo(_ info: ChannelNotificationInfo) {
        notificationInfo = info
        saveNotificationInfo()
    }
}
