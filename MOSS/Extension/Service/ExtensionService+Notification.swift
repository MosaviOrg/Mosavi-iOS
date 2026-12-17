//
//  ExtensionService+Notification.swift
//  MOSS
//

import UserNotifications

extension ExtensionService {

    // MARK: - Delivered Notification

    /// Removes delivered notifications of the same conversation from Notification Center; in the NSE, `excluding` keeps the current notification.
    func removeDeliveredNotifications(
        chatId: String,
        excluding requestIdentifier: String? = nil
    ) async {
        let notificationCenter = UNUserNotificationCenter.current()
        let deliveredNotifications = await notificationCenter.deliveredNotifications()
        let identifiers = deliveredNotifications.compactMap { notification -> String? in
            if notification.request.identifier == requestIdentifier {
                return nil
            }
            guard let deliveredChatId = notification.request.content.userInfo["chatId"] as? String,
                  deliveredChatId == chatId else {
                return nil
            }
            return notification.request.identifier
        }
        guard !identifiers.isEmpty else {
            return
        }
        notificationCenter.removeDeliveredNotifications(withIdentifiers: identifiers)
        ExtensionILog("Removed delivered notifications, chatId: \(chatId), count: \(identifiers.count)")
    }

    // MARK: - Chat Notification Active

    func hasActiveChatNotification(chatId: String) -> Bool {
        let chatStruct = getChatStruct(key: chatId)
        return chatStruct?[.notificationActive] as? Bool ?? false
    }

    func setActiveChatNotification(chatId: String, active: Bool) {
        var chatStruct = getChatStruct(key: chatId) ?? ChatDataStruct()
        chatStruct[.notificationActive] = active
        setChatStruct(key: chatId, chatStruct: chatStruct)
    }

    // MARK: - Chat Notification Unread Count

    func chatNotificationUnreadCount(chatId: String) -> Int {
        let chatStruct = getChatStruct(key: chatId)
        return chatStruct?[.notificationUnreadCount] as? Int ?? 0
    }

    func setChatNotificationUnreadCount(chatId: String, count: Int) {
        var chatStruct = getChatStruct(key: chatId) ?? ChatDataStruct()
        if count > 0 {
            chatStruct[.notificationUnreadCount] = count
        } else {
            chatStruct.removeValue(forKey: .notificationUnreadCount)
        }
        setChatStruct(key: chatId, chatStruct: chatStruct)
    }

    func setChatNotificationUnreadCounts(_ unreadCounts: [String: Int]) {
        guard !unreadCounts.isEmpty else {
            return
        }
        updateExtensionChatData { chatData in
            unreadCounts.forEach { chatId, count in
                var chatStruct = chatData[chatId] ?? ChatDataStruct()
                if count > 0 {
                    chatStruct[.notificationUnreadCount] = count
                } else {
                    chatStruct.removeValue(forKey: .notificationUnreadCount)
                }
                chatData[chatId] = chatStruct
            }
        }
    }

    @discardableResult
    func increaseChatNotificationUnreadCount(chatId: String) -> Int {
        let count = max(0, chatNotificationUnreadCount(chatId: chatId)) + 1
        setChatNotificationUnreadCount(chatId: chatId, count: count)
        return count
    }

    // MARK: - Chat Notification Cleanup

    /// Called when the user has actually read the conversation; also clears the active marker and the unread snapshot used by notification titles.
    func resetChatNotificationState(chatId: String) {
        guard var chatStruct = getChatStruct(key: chatId) else {
            return
        }
        chatStruct.removeValue(forKey: .notificationActive)
        chatStruct.removeValue(forKey: .notificationUnreadCount)
        setChatStruct(key: chatId, chatStruct: chatStruct)
    }

    /// Clears all temporary conversation notification state on logout/account switch.
    func clearAllChatNotificationStates() {
        removeExtensionChatValues(dataKeys: [
            .notificationActive,
            .notificationUnreadCount
        ])
    }
}
