//
//  NotificationService+Recall.swift
//  NotificationService
//

import UserNotifications

extension NotificationService {

    func shouldRecallNotification(userInfo: [String: Any]) -> Bool {
        guard let chatTypeValue = userInfo["chatType"] as? Int,
              let chatType = PushChatType(rawValue: chatTypeValue) else {
            return false
        }
        guard chatType == .dm || chatType == .group || chatType == .channel else {
            ExtensionILog("Should not recall notification, chatType: \(String(describing: chatType))")
            return false
        }
        guard let msgTypeValue = userInfo["msgType"] as? Int,
              let msgType = PushMessageType(rawValue: msgTypeValue) else {
            return false
        }
        var shouldRecall = false
        switch msgType {
        case .recall:
            shouldRecall = true
        default:
            break
        }
        ExtensionILog("Should recall notification: \(shouldRecall)")
        return shouldRecall
    }

    func recallNotification(userInfo: [String: Any]) async {
        guard let eventId = userInfo["eventId"] as? String else {
            ExtensionILog("Recall notification missing eventId")
            return
        }
        ExtensionILog("Recall notification eventId: \(eventId)")
        let notificationCenter = UNUserNotificationCenter.current()
        let deliveredNotifications = await notificationCenter.deliveredNotifications()
        let findNotification = deliveredNotifications.first { notification in
            guard let userInfo = notification.request.content.userInfo as? [String: Any] else {
                return false
            }
            guard let _eventId = userInfo["eventId"] as? String else {
                return false
            }
            return eventId == _eventId
        }
        guard let findNotification else {
            ExtensionILog("Recall notification not found eventId: \(eventId)")
            return
        }
        let identifiers = [findNotification.request.identifier]
        notificationCenter.removeDeliveredNotifications(withIdentifiers: identifiers)
        ExtensionILog("Recall notification success eventId: \(eventId)")
    }

}
