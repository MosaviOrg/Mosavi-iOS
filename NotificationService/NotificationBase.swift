//
//  NotificationBase.swift
//  MOSS
//

import Foundation

func localizedString(_ key: String) -> String {
    guard let language = extensionService.appLanguage,
          let path = Bundle.main.path(forResource: language, ofType: "lproj"),
          let bundle = Bundle(path: path) else {
        return NSLocalizedString(key, comment: "")
    }
    let localizedString = bundle.localizedString(forKey: key, value: nil, table: nil)
    return localizedString
}

/// Determines whether a call push is a missed call delivered through the regular notification channel.
/// The caller must first confirm via msgType that the message is a call, to avoid parsing the message type again here.
/// An incoming call carries non-empty voipData; a missed call notification omits the field or carries an empty string.
func isMissedCallNotification(userInfo: [String: Any]) -> Bool {
    guard let voipData = userInfo["voipData"] as? String else {
        return true
    }
    return voipData.isEmpty
}

/// Builds the regular call notification body from the caller's completed missed-call check, avoiding re-reading the push data.
func callNotificationText(isMissedCall: Bool) -> String? {
    guard isMissedCall else {
        return nil
    }
    return localizedString("message_tag_missed_call")
}

extension PushMessageType {
    var msgText: String {
        switch self {
        case .text:
            return ""
        case .image:
            return localizedString("message_tag_photo")
        case .video:
            return localizedString("message_tag_video")
        case .contactCard:
            return localizedString("message_tag_contact")
        case .groupCard:
            return localizedString("message_tag_group_card")
        case .channelCard:
            return localizedString("message_tag_channel_card")
        case .voice:
            return localizedString("message_tag_audio")
        case .recall:
            return localizedString("message_recall_inform_other")
        case .file:
            return localizedString("message_tag_file")
        case .sendRequest:
            return localizedString("message_tag_friend_invitation")
        case .reserved13, .reserved14, .reserved15, .reserved16, .reserved17:
            // Unsupported legacy message types use the generic new message text
            return localizedString("message_tag_new_message")
        default:
            return ""
        }
    }
}
