//
//  NotificationService.swift
//  NotificationService
//

import UserNotifications
import MossClientCore

class NotificationService: UNNotificationServiceExtension {

    var contentHandler: ((UNNotificationContent) -> Void)?
    var bestAttemptContent: UNMutableNotificationContent?

    override func didReceive(_ request: UNNotificationRequest,
                             withContentHandler contentHandler: @escaping (UNNotificationContent) -> Void) {
        MSLogger.setupAppGroupLogging()
        self.contentHandler = contentHandler
        self.bestAttemptContent = (request.content.mutableCopy() as? UNMutableNotificationContent)

        if let bestAttemptContent = bestAttemptContent {
            guard let userInfo = request.content.userInfo as? [String: Any] else {
                return
            }
            // init database before build content
            initDatabase()
            logPushInfo(userInfo)
            if shouldRecallNotification(userInfo: userInfo) {
                Task {
                    await recallNotification(userInfo: userInfo)
                }
            }
            if canHandle(userInfo: userInfo) {
                let content = buildContent(userInfo: userInfo)
                if let title = content.title {
                    bestAttemptContent.title = title
                }
                if let body = content.body {
                    bestAttemptContent.body = body
                }
                applyChannelNotificationPolicy(
                    userInfo: userInfo,
                    requestIdentifier: request.identifier,
                    content: bestAttemptContent
                )

                contentHandler(bestAttemptContent)
                // recall sub, other add
                operateAppBadge(userInfo: userInfo)
            } else {
                // https://developer.apple.com/documentation/bundleresources/entitlements/com_apple_developer_usernotifications_filtering
                // Do not show notification
                ExtensionELog("NotificationService no need handle push")
//                contentHandler(UNNotificationContent())
            }
        }
    }

    override func serviceExtensionTimeWillExpire() {
        // Called just before the extension will be terminated by the system.
        // Use this as an opportunity to deliver your "best attempt" at modified content, otherwise the original push payload will be used.
        if let contentHandler = contentHandler, let bestAttemptContent =  bestAttemptContent {
            contentHandler(bestAttemptContent)
        }
    }

    // MARK: - Log

    private func logPushInfo(_ userInfo: [String: Any]) {
        let chatType = (userInfo["chatType"] as? Int).map(String.init) ?? "nil"
        let msgType = (userInfo["msgType"] as? Int).map(String.init) ?? "nil"
        let kind = (userInfo["kind"] as? Int).map(String.init) ?? "nil"
        let chatId = userInfo["chatId"] as? String ?? "nil"
        let eventId = userInfo["eventId"] as? String ?? "nil"

        ExtensionILog(
            "NotificationService received push chatType: \(chatType), msgType: \(msgType), kind: \(kind), "
                + "chatId: \(chatId), eventId: \(eventId)"
        )
    }

    // MARK: - Build

    private func canHandle(userInfo: [String: Any]) -> Bool {
        guard let chatTypeValue = userInfo["chatType"] as? Int,
              let chatType = PushChatType(rawValue: chatTypeValue) else {
            ExtensionELog("Can not handle invalid chatType")
            return false
        }
        ExtensionILog("Can handle chatType: \(chatType)")
        switch chatType {
        case .dm, .group, .groupNotification, .channel, .channelNotification:
            return true
            // FIX: mute state controlled by server
//            let isMute = extensionService.getExtensionChatIsMute(key: chatId)
//            return !isMute
        case .team:
            return true
        }
    }

    private func buildContent(userInfo: [String: Any]) -> (title: String?, body: String?) {
        guard let chatTypeValue = userInfo["chatType"] as? Int,
              let chatType = PushChatType(rawValue: chatTypeValue) else {
            ExtensionELog("Build content invalid chatType")
            return (nil, nil)
        }
        switch chatType {
        case .dm:
            return buildDMContent(userInfo: userInfo)
        case .group:
            return buildGroupContent(userInfo: userInfo)
        case .groupNotification:
            return buildGroupNotificationContent(userInfo: userInfo)
        case .channel:
            return buildChannelContent(userInfo: userInfo)
        case .channelNotification:
            return buildChannelNotificationContent(userInfo: userInfo)
        case .team:
            ExtensionILog("Build content chatType team")
            return (nil, nil)
        }
    }

    private func operateAppBadge(userInfo: [String: Any]) {
        extensionService.forceSynchronize()
        var badgeCount = extensionService.appBadgeCount
        // No need deal with badge if app in foreground
        if extensionService.appForeground {
            ExtensionILog("App in foreground, no need deal with badge, current badge: \(badgeCount)")
            return
        }
        let msgTypeValue = (userInfo["msgType"] as? Int) ?? 0
        let msgType: PushMessageType = .init(rawValue: msgTypeValue) ?? .none
        ExtensionILog("Operate app badge, current badge: \(badgeCount), msgType: \(msgType)")
        switch msgType {
        case .recall:
            badgeCount -= 1
            ExtensionILog("Recall message, badge -1")
        case .call:
            // Only missed calls increase the badge as notification banner messages; the incoming call invitation itself is not counted.
            if isMissedCallNotification(userInfo: userInfo) {
                badgeCount += 1
                ExtensionILog("Missed call message, badge +1")
            }
        default:
            ExtensionILog("Normal message, badge +1")
            badgeCount += 1
        }
        let notificationCenter = UNUserNotificationCenter.current()
        if #available(iOSApplicationExtension 16.0, *) {
            notificationCenter.setBadgeCount(badgeCount)
        } else {
            bestAttemptContent?.badge = ((badgeCount) as NSNumber)
        }
        extensionService.appBadgeCount = badgeCount
        ExtensionILog("Operate app badge, new badge: \(badgeCount)")
    }
}

extension NotificationService {

    // MARK: - Mention

    func isMentioningCurrentUser(userInfo: [String: Any]) -> Bool {
        let mentions = mentions(userInfo: userInfo)
        guard !mentions.isEmpty else {
            return false
        }
        if mentions.contains("All") {
            return true
        }
        guard let currentPubkey = extensionService.userPubkey, !currentPubkey.isEmpty else {
            return false
        }
        return mentions.contains(currentPubkey)
    }

    func mentions(userInfo: [String: Any]) -> [String] {
        if let mentions = userInfo["mentions"] as? [String] {
            return mentions
        }
        if let mentions = userInfo["mentions"] as? [Any] {
            return mentions.compactMap { $0 as? String }
        }
        if let mention = userInfo["mentions"] as? String, !mention.isEmpty {
            if let data = mention.data(using: .utf8),
               let mentions = try? JSONDecoder().decode([String].self, from: data) {
                return mentions
            }
            return [mention]
        }
        return []
    }
}
