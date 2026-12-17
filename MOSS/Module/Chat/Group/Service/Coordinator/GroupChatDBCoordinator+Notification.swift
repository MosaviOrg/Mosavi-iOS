//
//  GroupChatDBCoordinator+Notification.swift
//  MOSS
//

import MossClientDB
import MossKit

extension SettingsEntityName {
    static var groupNotificationInfo = registerName("groupNotificationInfo")
}

extension GroupChatDBCoordinator {

    func loadNotficationInfo() {
        let info: GroupNotificationInfo? = SettingsOpr.shared.findByName(name: .groupNotificationInfo)
        notificationInfo = info
    }

    func saveNotificationInfo() {
        try? SettingsOpr.shared.upsert(name: .groupNotificationInfo, value: notificationInfo)
        // reload contact tab UI
        let unreadCount = notificationInfo?.unreadCount ?? 0
        let userInfo: [String: Any] = ["unread_count": unreadCount]
        NotificationCenter.default.post(name: .groupNotificationDidChanged, object: nil, userInfo: userInfo)
    }

    func updateNotificationInfo(_ info: GroupNotificationInfo) {
        notificationInfo = info
        saveNotificationInfo()
    }
}
