//
//  PushApiDefines.swift
//  MOSS
//

import Foundation

/// - Warning: RawValue must equal to ``MessageType``
enum PushMessageType: Int {
    case none = 0
    case text = 1
    case image = 2
    case video = 3
    case contactCard = 4
    case groupCard = 5
    /// Voice message
    case voice = 6
    /// Audio/video call
    case call = 7
    case emoji = 8
    /// Recalled message
    case recall = 9
    case notification = 10
    case file = 11
    /// Group call (unused by notifications; group calls also use 7 call)
    case groupCall = 12
    /// Reserved legacy message types (13-17) that this client does not support
    case reserved13 = 13
    case reserved14 = 14
    case reserved15 = 15
    case reserved16 = 16
    case reserved17 = 17
    /// Channel card
    case channelCard = 18

    /// Friend request
    case sendRequest = 1001
}

enum PushChatType: Int {
    /// DM
    case dm = 1
    /// Group chat
    case group = 2
    /// Team
    case team = 3
    /// Group notification
    case groupNotification = 6
    /// Channel
    case channel = 12
    /// Channel notification
    case channelNotification = 13
}

public struct PushMessageExtra: Codable {
    // Voice message duration
    var duration: Int?

    // Push version
    // 1. content not encrypted. App version 1.0.2 default
    // 2. content encrypted
    var version: Int? = 2

    static func voiceMsgExtra(duration: Int) -> Self {
        return Self.init(duration: duration)
    }

    /// Build self with Push notification userInfo
    static func buildExtra(with userInfo: [AnyHashable: Any]) -> Self? {
        guard let extraStr = userInfo["extra"] as? String,
              let jsonData = extraStr.data(using: .utf8) else {
            return nil
        }
        let pushMessageExtra = try? JSONDecoder().decode(PushMessageExtra.self, from: jsonData)
        return pushMessageExtra
    }
}

public struct PushMessageVoIPData: Codable {
    enum VoIPPushType: String, Codable {
        case INITIATED = "CALL_INITIATED"
        case CANCEL = "CALL_CANCEL"
    }

    let type: VoIPPushType
    let uuid: String    // unique uuid created by caller
    let handle: String  // caller pubkey
}
public struct PushMessageParams: Codable {
    let msgType: Int
    let chatType: Int
    let chatId: String
    let username: String
    let content: String
    let eventId: String
    var kind: Int?
    // pubkey of the message sender
    var pubkey: String?
    /// ```PushMessageExtra``` json string maybe nil
    var extra: String?

    // Only for group
    var groupName: String?
    var mentions: [String]?
    // Latest genPubkey of the group the message belongs to
    var genPubkey: String?

    // Only for channel
    var channelName: String?
}

public struct PushMuteParams: Codable {
    let chatType: Int
    let chatId: String
    let isMute: Bool
}

/// Maximum length of the original message content allowed when pushing
public let MAX_PUSH_CONTENT_LENGTH = 20
