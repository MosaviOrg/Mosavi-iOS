//
//  MessageEntity+LastMsg.swift
//  MOSS
//

import MossClientDB
import Foundation
import MossKit
import MossNostrKit

extension MessageEntity {

    var currentPubkey: String {
        return AccountServiceInstance()?.loginPubkey ?? ""
    }

    func lastMsg(lastUserName: String?, chatID: String, chatType: ChatType) -> String {
        var result = ""
        // Incompatible message: use the fallback text as the last message content
        if incompatible == true {
            return fallbackText
        }

        switch type {
        case .text, .emoji:
            result = formatTextMessage()
        case .image:
            result = formatMediaMessage(tag: "message_tag_photo")
        case .video:
            result = formatMediaMessage(tag: "message_tag_video")
        case .contactCard:
            result = formatMediaMessage(tag: "message_tag_contact")
        case .groupCard:
            result = formatMediaMessage(tag: "message_tag_group_card")
        case .channelCard:
            result = formatMediaMessage(tag: "message_tag_channel_card")
        case .voice:
            result = formatVoiceMessage()
        case .call:
            result = formatCallMessage()
        case .recall:
            result = formatRecallMessage(lastUserName: lastUserName)
        case .notification:
            result = formatNotificationText(chatId: chatId).text
        case .file:
            result = formatFileMessage()
        case .startChatHint:
            result = formatStartChatHintText()
        case .groupCall:
            result = formatGroupCallText(lastUserName: lastUserName, chatID: chatID)
        case .disappearing:
            result = formatDisappearingHintText(lastUserName: lastUserName, chatID: chatID, chatType: chatType)
        case .unsupported:
            // Unsupported message types show their fallback text
            result = fallbackText
        default:
            result = plaintext.cleanAndReplaceNewlines()
        }

        return result
    }

    func formatDisappearingHintText(lastUserName: String?, chatID: String, chatType: ChatType) -> String {
        if currentPubkey == pubkey {
            // self send
            return formatDisappearingHintTextSendBySelf()
        } else {
            // other send
            return formatDisappearingHintTextSendByOther(lastUserName: lastUserName, chatID: chatID, chatType: chatType)
        }
    }

    // MARK: - Private

    private func formatTextMessage() -> String {
        return plaintext.cleanAndReplaceNewlines()
    }

    private func formatMediaMessage(tag: String) -> String {
        return "[\("\(tag)".localized)]"
    }

    private func formatVoiceMessage() -> String {
        var result = "[\("message_tag_audio".localized)]"
        if let duration = duration {
            let durationText = String(Int(duration / 1000)) + "\""
            result += " " + durationText
        }
        return result
    }

    private func formatCallMessage() -> String {
        if tagExtra?.chatCallType == ChatCallType.video.rawValue {
            return "[\("message_tag_video_call".localized)]"
        } else if tagExtra?.chatCallType == ChatCallType.voice.rawValue {
            return "[\("message_tag_voice_call".localized)]"
        }
        return ""
    }

    private func formatRecallMessage(lastUserName: String?) -> String {
        if currentPubkey == pubkey {
            return "\("message_recall_inform_self".localized)"
        } else {
            return "\(lastUserName ?? "") \("message_recall_inform_other".localized)"
        }
    }

    private func formatFileMessage() -> String {
        return "[\("message_tag_file".localized)] \(tagExtra?.fileName ?? "")"
    }

    private func formatStartChatHintText() -> String {
        return "chat_single_content_new_added_self_ios".localized
    }

    private func formatGroupCallText(lastUserName: String?, chatID: String) -> String {
        guard let callStateValue = tagExtra?.chatCallState else {
            return ""
        }
        let callState = ChatCallState(rawValue: callStateValue)
        switch callState {
        case .busy:
            return "call_group_call_not_joined_label".localized
        case .ended:
            return "message_inform_group_call_ended".localized
        case .created:
            if let lastUserName {
                return "\(lastUserName) \("message_inform_group_call_started".localized)"
            } else {
                return "\("message_inform_group_call_started".localized)"
            }
        default:
            return ""
        }
    }

    private func formatDisappearingHintTextSendBySelf() -> String {
        guard let disappearingTag = tags.first(where: { $0.name == TagName.disappearing.rawValue }) else {
            return ""
        }
        var openState = DisappearingTagValue(rawValue: disappearingTag.value) ?? .close
        let ttl = Int(disappearingTag.otherParameters.first ?? "0") ?? 0
        if ttl == 0 {
            openState = .close
        }
        switch openState {
        case .open:
            // Notifications on
            let timeLocalized = TimeUnitLocalized.localizedDurationString(ttl)
            return String(format: "chat_disappear_msg_chat_page_self_enabled_tip".localized, timeLocalized)
        case .close:
            // Notifications off
            return "chat_disappear_msg_chat_page_self_disabled_tip".localized
        }
    }

    private func formatDisappearingHintTextSendByOther(lastUserName: String?, chatID: String, chatType: ChatType) -> String {
        guard let disappearingTag = tags.first(where: { $0.name == TagName.disappearing.rawValue }) else {
            return ""
        }
        var openState = DisappearingTagValue(rawValue: disappearingTag.value) ?? .close
        let ttl = Int(disappearingTag.otherParameters.first ?? "0") ?? 0
        if ttl == 0 {
            openState = .close
        }

        var userName = NostrUtils.shortenPubkey(pubkey)
        if let lastUserName {
            userName = lastUserName
        } else {
            switch chatType {
            case .dm:
                if let userEntity = UserMetadataOpr.shared.find(pubkey: self.pubkey) {
                    userName = userEntity.aliasUserName
                }
            case .channel:
                let channelUserName = ChannelMemberOpr.shared.findChannelUserNameForMessage(channelId: chatID, pubkey: pubkey)
                userName = channelUserName
            case .group:
                let groupUserName = GroupMemberOpr.shared.findGroupUserName(groupId: chatID, pubkey: pubkey)
                userName = groupUserName
            case .team:
                break
            }
        }

        switch openState {
        case .open:
            // Notifications on
            let timeLocalized = TimeUnitLocalized.localizedDurationString(ttl)
            return String(format: "chat_disappear_msg_chat_page_other_enabled_tip".localized, userName, timeLocalized)
        case .close:
            // Notifications off
            return String(format: "chat_disappear_msg_chat_page_other_disabled_tip".localized, userName)
        }
    }
}
