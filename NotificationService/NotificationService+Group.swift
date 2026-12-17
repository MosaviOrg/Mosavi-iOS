//
//  NotificationService.swift
//  MOSS
//

extension NotificationService {

    func buildGroupContent(userInfo: [String: Any]) -> (title: String, body: String) {
        var title = ""
        var body = ""
        guard extensionService.enableShowPreviewText() else {
            title = localizedString("app_name")
            body = localizedString("message_tag_new_message")
            ExtensionILog("Show group message without preview text")
            return (title, body)
        }

        let msgTypeValue = (userInfo["msgType"] as? Int) ?? 0
        let msgType: PushMessageType = .init(rawValue: msgTypeValue) ?? .none

        let chatId = userInfo["chatId"] as? String
        var groupName = (userInfo["groupName"] as? String) ?? ""
        if let chatId,
           let chatName = extensionService.getExtensionChatName(key: chatId),
           chatName.count > 0 {
            groupName = chatName
        }
        title = groupName

        var username = (userInfo["username"] as? String) ?? ""
        // 1.7.0 Add: try to find name from DB
        if let userPubkey = userInfo["userPubkey"] as? String, userPubkey.count > 0 {
            username = ExtensionUserEntityOpr.shared.findUserName(pubkey: userPubkey, groupId: chatId)
        }

        switch msgType {
        case .none:
            let content = userInfo["content"] as? String ?? ""
            ExtensionILog("Show group message with none type")
            return (title, content)
        case .text:
            // Text messages only use the version in the regular extra to decide whether to decrypt.
            let extra = PushMessageExtra.buildExtra(with: userInfo)
            let mentionSelf = isMentioningCurrentUser(userInfo: userInfo)
            body = buildTextMessageBody(userInfo: userInfo, username: username, mentionSelf: mentionSelf, extra: extra)
            ExtensionILog("Show group message with text type")
        case .call:
            // Regular group call notifications only handle missed calls; incoming call invitations are still shown via the VoIP channel.
            let isMissedCall = isMissedCallNotification(userInfo: userInfo)
            if isMissedCall {
                title = groupName
            } else {
                // Group call notification, special handling: the title shows the user name
                title = username
            }
            body = callNotificationText(isMissedCall: isMissedCall) ?? ""
            ExtensionILog("Show group message with call type")
        case .voice:
            // Voice messages only use the millisecond duration in the regular extra.
            let extra = PushMessageExtra.buildExtra(with: userInfo)
            let durationText = String(Int((extra?.duration ?? 0) / 1000))
            body = username + ": " + "[\(msgType.msgText)] " + durationText + "\""
            ExtensionILog("Show group message with voice type")
        default:
            body = username + ": " + "[\(msgType.msgText)]"
            ExtensionILog("Show group message with default \(msgType)")
        }

        return (title, body)
    }

    private func buildTextMessageBody(userInfo: [String: Any], username: String, mentionSelf: Bool, extra: PushMessageExtra?) -> String {
        var body = ""
        if let extra, let version = extra.version, version > 1 {
            if let content = decryptedGroupContent(userInfo: userInfo) {
                if mentionSelf {
                    body = username + " " + localizedString("message_tag_mentioned_in_group")
                } else {
                    body = username + ": " + content
                }
                ExtensionILog("Show group message with text and decrypted, version > 1")
            } else {
                // missing content or pubkey or genPubkey
                ExtensionILog("Show group message with text but not decrypted, version > 1")
                return localizedString("message_tag_new_message")
            }
        } else {
            if mentionSelf {
                body = username + " " + localizedString("message_tag_mentioned_in_group")
            } else {
                let content = userInfo["content"] as? String ?? ""
                body = username + ": " + content
            }
            ExtensionILog("Show group message with text, version = 1")
        }
        return body
    }

    private func decryptedGroupContent(userInfo: [String: Any]) -> String? {
        if let text = userInfo["content"] as? String,
           let pubkey = userInfo["pubkey"] as? String,
           let genPubkey = userInfo["genPubkey"] as? String,
           let content = extensionService.decryptedContent(text, pubkey: pubkey, genPubkey: genPubkey) {
            ExtensionILog("Successfully decrypted group message content")
            return content
        }
        ExtensionELog("Failed to decrypt group message content")
        return nil
    }

    func buildGroupNotificationContent(userInfo: [String: Any]) -> (title: String, body: String) {
        var title = ""
        var body = ""
        guard extensionService.enableShowPreviewText() else {
            title = localizedString("app_name")
            body = localizedString("message_tag_new_message")
            ExtensionILog("Show group notification without preview text")
            return (title, body)
        }

        if let chatId = userInfo["chatId"] as? String,
           let chatName = extensionService.getExtensionChatName(key: chatId),
           chatName.count > 0 {
            title = chatName
        }
        if title.isEmpty {
            title = localizedString("app_name")
        }

        // chatType = groupNotification, msgType = 0:
        // no local parsing for title/body template, content is server-side localized text.
        body = userInfo["content"] as? String ?? ""
        if body.isEmpty {
            body = localizedString("message_tag_new_message")
        }
        ExtensionILog("Show group notification")
        return (title, body)
    }
}
