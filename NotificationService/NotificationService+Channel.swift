//
//  NotificationService+Channel.swift
//  MOSS
//

import UserNotifications

extension NotificationService {
    /// Builds the title and body of a regular channel message push.
    /// Note: this function advances the channel notification unread snapshot; call it only once per push to avoid counting unread twice.
    func buildChannelContent(userInfo: [String: Any]) -> (title: String, body: String) {
        let chatId = userInfo["chatId"] as? String
        let msgTypeValue = (userInfo["msgType"] as? Int) ?? 0
        let msgType: PushMessageType = .init(rawValue: msgTypeValue) ?? .none
        let unreadCount: Int
        if let chatId {
            if msgType == .recall {
                unreadCount = extensionService.chatNotificationUnreadCount(chatId: chatId)
            } else {
                unreadCount = extensionService.increaseChatNotificationUnreadCount(chatId: chatId)
            }
        } else {
            unreadCount = 0
        }

        guard extensionService.enableShowPreviewText() else {
            ExtensionILog("Show channel message without preview text")
            return (localizedString("app_name"), localizedString("message_tag_new_message"))
        }

        return buildChannelContent(userInfo: userInfo, unreadCount: unreadCount)
    }

    /// Builds display content from the already computed notification unread count; this function does not modify notification state.
    private func buildChannelContent(
        userInfo: [String: Any],
        unreadCount: Int
    ) -> (title: String, body: String) {
        let msgTypeValue = (userInfo["msgType"] as? Int) ?? 0
        let msgType: PushMessageType = .init(rawValue: msgTypeValue) ?? .none
        let chatId = userInfo["chatId"] as? String
        let title = buildChannelTitle(chatId: chatId, userInfo: userInfo, unreadCount: unreadCount)

        let content = userInfo["content"] as? String ?? ""
        let username = (userInfo["username"] as? String) ?? ""
        var body: String

        switch msgType {
        case .none, .text:
            body = buildChannelTextBody(userInfo: userInfo, username: username, content: content)
            ExtensionILog("Show channel message with text type")
        case .voice:
            // Channel voice messages parse the duration from the regular extra only in this branch.
            let extra = PushMessageExtra.buildExtra(with: userInfo)
            if let duration = extra?.duration {
                let durationText = String(Int(duration / 1000))
                body = buildChannelSenderBody(username: username, content: "[\(msgType.msgText)] " + durationText + "\"")
            } else {
                body = buildChannelSenderBody(username: username, content: "[\(msgType.msgText)]")
            }
            ExtensionILog("Show channel message with voice type")
        case .recall:
            let recallText = username.isEmpty
                ? localizedString("message_recall_inform_other")
                : username + " " + localizedString("message_recall_inform_other")
            body = recallText
            ExtensionILog("Show channel message with recall type")
        default:
            body = buildChannelSenderBody(username: username, content: "[\(msgType.msgText)]")
            ExtensionILog("Show channel message with default \(msgType)")
        }

        return (title, body)
    }

    /// Builds the channel notification title; when the unread count is greater than 1, the title is prefixed with the unread count.
    private func buildChannelTitle(
        chatId: String?,
        userInfo: [String: Any],
        unreadCount: Int
    ) -> String {
        var channelName = (userInfo["channelName"] as? String) ?? ""
        if let chatId,
           let chatName = extensionService.getExtensionChatName(key: chatId),
           chatName.count > 0 {
            channelName = chatName
        }
        if unreadCount > 1 {
            let displayCount = unreadCount > 99 ? "99+" : "\(unreadCount)"
            return "[\(displayCount)]\(channelName)"
        }
        return channelName
    }

    /// Builds the channel text body; when the current user or @all is mentioned, the channel-specific mention text is shown.
    private func buildChannelTextBody(userInfo: [String: Any], username: String, content: String) -> String {
        if isMentioningCurrentUser(userInfo: userInfo) {
            return username + " " + localizedString("message_tag_mentioned_in_channel")
        }
        return buildChannelSenderBody(username: username, content: content)
    }

    /// Joins the sender and message content; when the sender is empty only the content is shown, avoiding ": content".
    private func buildChannelSenderBody(username: String, content: String) -> String {
        guard !username.isEmpty else {
            return content
        }
        return username + ": " + content
    }

    /// Builds the title and body of a channel notification-type push; content is provided by the server.
    func buildChannelNotificationContent(userInfo: [String: Any]) -> (title: String, body: String) {
        var title = ""
        var body = ""
        guard extensionService.enableShowPreviewText() else {
            title = localizedString("app_name")
            body = localizedString("message_tag_new_message")
            ExtensionILog("Show channel notification without preview text")
            return (title, body)
        }

        if let chatId = userInfo["chatId"] as? String,
           let chatName = extensionService.getExtensionChatName(key: chatId),
           chatName.count > 0 {
            title = chatName
        }
        if title.isEmpty {
            title = userInfo["channelName"] as? String ?? ""
        }
        if title.isEmpty {
            title = localizedString("app_name")
        }

        body = userInfo["content"] as? String ?? ""
        if body.isEmpty {
            body = localizedString("message_tag_new_message")
        }
        ExtensionILog("Show channel notification")
        return (title, body)
    }
}

extension NotificationService {
    /// Applies the notification behavior policy of regular channel message pushes.
    /// Only system notification behavior is handled here; title/body are not rewritten. Content is generated by `buildChannelContent(userInfo:)`.
    func applyChannelNotificationPolicy(
        userInfo: [String: Any],
        requestIdentifier: String,
        content: UNMutableNotificationContent
    ) {
        guard let chatTypeValue = userInfo["chatType"] as? Int,
              PushChatType(rawValue: chatTypeValue) == .channel,
              let chatId = userInfo["chatId"] as? String,
              chatId.isEmpty == false else {
            return
        }

        let isMention = isMentioningCurrentUser(userInfo: userInfo)
        let hasActiveNotification = extensionService.hasActiveChatNotification(chatId: chatId)
        content.threadIdentifier = "ch_\(chatId)"

        let msgTypeValue = (userInfo["msgType"] as? Int) ?? 0
        let msgType: PushMessageType = .init(rawValue: msgTypeValue) ?? .none
        if msgType == .recall {
            content.interruptionLevel = .passive
        } else if isMention {
            content.interruptionLevel = .timeSensitive
        } else {
            content.interruptionLevel = hasActiveNotification ? .passive : .active
        }

        if (isMention || !hasActiveNotification) && content.sound == nil {
            content.sound = .default
        }

        if msgType != .recall {
            extensionService.setActiveChatNotification(chatId: chatId, active: true)
        }
        Task {
            await extensionService.removeDeliveredNotifications(
                chatId: chatId,
                excluding: requestIdentifier
            )
        }
    }
}
