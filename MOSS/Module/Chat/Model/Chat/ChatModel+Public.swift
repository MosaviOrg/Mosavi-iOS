//
//  ChatModel+Public.swift
//  MOSS
//

import MossClientNet
import Foundation
import MossClientUI

extension ChatModel {
    var badgeText: String? {
        if badgeCount == 0 {
            return nil
        } else {
            return badgeCount > 999 ? "999+" : "\(badgeCount)"
        }
    }

    var lastMsgText: String {
        var result = ""
        if hideBadgeCount {
            result += badgeCount > 0 ? "[\(badgeText ?? "")] " : ""
        }
        switch chatType {
        case .dm, .team:
            if let lastMessage {
                result += lastMessage.lastMsg(lastUserName: lastUserName, chatID: chatID, chatType: chatType)
            }
        case .group, .channel:
            switch lastMessage?.type {
            case .recall, .groupCall, .disappearing, .notification:
                // Not show user name when recall/groupCall/disappearing/notification
                break
            default:
                if let lastUserName {
                    result += "\(lastUserName): "
                }
            }
            if let lastMessage {
                result += lastMessage.lastMsg(lastUserName: lastUserName, chatID: chatID, chatType: chatType)
            }
        }

        return result
    }

    var lastMsgColor: UIColor {
        if chatType == .dm,
           lastMessage?.type == .voice,
           lastMessage?.extra?.isPlayed == false {
            return .error6
        } else {
            return .textColorPlaceholder
        }
    }

    /// Used for chat list time display; the string converted from chatTime
    var timeText: String? {
        let maxTime = chatTime
        if maxTime == 0 {
            return nil
        }
        let time = Date(timeIntervalSince1970: TimeInterval(maxTime))
        return TimeTextFormatter.messageTimeText(time: time)
    }
}
