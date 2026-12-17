//
//  NotificationService+DM.swift
//  MOSS
//

import Foundation

extension NotificationService {

    func buildDMContent(userInfo: [String: Any]) -> (title: String, body: String) {
        var title = ""
        var body = ""
        guard extensionService.enableShowPreviewText() else {
            title = localizedString("app_name")
            body = localizedString("message_tag_new_message")
            ExtensionILog("Show dm message without preview text")
            return (title, body)
        }

        let msgTypeValue = (userInfo["msgType"] as? Int) ?? 0
        let msgType: PushMessageType = .init(rawValue: msgTypeValue) ?? .none

        if let chatId = userInfo["chatId"] as? String,
           let userName = extensionService.getExtensionChatName(key: chatId),
           userName.count > 0 {
            title = userName
        } else {
            title = userInfo["username"] as? String ?? ""
        }

        switch msgType {
        case .none:
            let content = userInfo["content"] as? String ?? ""
            ExtensionILog("Show dm message with none type")
            return (title, content)
        case .text:
            // Text messages only use the version in the regular extra to decide whether to decrypt.
            let extra = PushMessageExtra.buildExtra(with: userInfo)
            if let extra, let version = extra.version, version > 1 {
                if let content = decryptedDMContent(userInfo: userInfo) {
                    body = content
                    ExtensionILog("Show dm message with text and decrypted, version > 1")
                } else {
                    // can not decrypt content
                    title = localizedString("app_name")
                    body = localizedString("message_tag_new_message")
                    ExtensionILog("Show dm message with text but not decrypted, version > 1")
                }
            } else {
                body = userInfo["content"] as? String ?? ""
                ExtensionILog("Show dm message with text, version = 1")
            }
        case .voice:
            // Voice messages only use the millisecond duration in the regular extra.
            let extra = PushMessageExtra.buildExtra(with: userInfo)
            let durationText = String(Int((extra?.duration ?? 0) / 1000))
            body = msgType.msgText + " " + durationText + "\""
            ExtensionILog("Show dm message with voice")
        case .call:
            // Incoming calls are handled by the VoIP channel; regular notifications only show the missed call text.
            let isMissedCall = isMissedCallNotification(userInfo: userInfo)
            body = callNotificationText(isMissedCall: isMissedCall) ?? ""
            ExtensionILog("Show dm message with call")
        case .groupCard:
            let prefix = "[\(msgType.msgText)]"
            let content = decryptedDMContent(userInfo: userInfo)
            body = prefix + (content ?? "")
            ExtensionILog("Show dm message with \(msgType)")
        default:
            body = "[\(msgType.msgText)]"
            ExtensionILog("Show dm message with other type")
        }

        return (title, body)
    }

    private func decryptedDMContent(userInfo: [String: Any]) -> String? {
        if let text = userInfo["content"] as? String,
           let pubkey = userInfo["pubkey"] as? String,
           let content = extensionService.decryptedContent(text, pubkey: pubkey) {
            ExtensionILog("Successfully decrypted dm content")
            return content
        }
        ExtensionELog("Failed to decrypt dm content")
        return nil
    }
}
