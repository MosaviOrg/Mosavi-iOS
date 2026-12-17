//
//  MessageModelDefines.swift
//  MOSS
//

import MossClientDB
import Foundation

enum MessageModelType: CaseIterable {
    case text
    case image
    case video
    case encryptedImage
    case encryptedVideo
    case contact
    case groupCard
    case channelCard
    case voice
    case encryptedVoice
    case dmCall
    case recall
    case notification
    case date
    case file
    case encryptedFile
    case groupCall
    case teamContent
    case incompatible

    var modelClass: MessageModel.Type {
        switch self {
        case .text:
            return MessageTextModel.self
        case .image:
            return MessageImageModel.self
        case .video:
            return MessageVideoModel.self
        case .encryptedImage:
            return EncryptedImageMessageModel.self
        case .encryptedVideo:
            return EncryptedVideoMessageModel.self
        case .contact:
            return MessageContactModel.self
        case .groupCard:
            return MessageGroupCardModel.self
        case .channelCard:
            return MessageChannelCardModel.self
        case .voice:
            return MessageVoiceModel.self
        case .encryptedVoice:
            return EncryptedVoiceMessageModel.self
        case .dmCall:
            return MessagePrivateCallModel.self
        case .recall:
            return MessageRecallModel.self
        case .notification:
            return MessageNotificationModel.self
        case .date:
            return MessageDateModel.self
        case .file:
            return MessageFileModel.self
        case .encryptedFile:
            return EncryptedFileMessageModel.self
        case .groupCall:
            return MessageGroupCallModel.self
        case .teamContent:
            return MessageTeamContentModel.self
        case .incompatible:
            return MessageIncompatibleModel.self
        }
    }
}

extension MessageEntity {
    var modelType: MessageModelType {
        // If the message is incompatible with the current version, return incompatible
        if incompatible == true {
            return .incompatible
        }

        // File-type messages keep the original MessageType; the display layer uses the encrypted model based on fileKey.
        let hasFileKey = tagExtra?.fileKey != nil

        switch type {
        case .text, .greeting, .startChat:
            return .text
        case .image:
            return hasFileKey ? .encryptedImage : .image
        case .video:
            return hasFileKey ? .encryptedVideo : .video
        case .contactCard:
            return .contact
        case .groupCard:
            return .groupCard
        case .channelCard:
            return .channelCard
        case .voice:
            return hasFileKey ? .encryptedVoice : .voice
        case .call:
            return .dmCall
        case .emoji:
            return .text
        case .recall:
            return .recall
        case .notification, .greetingHint, .blockedHint, .deletedHint, .startChatHint, .disappearing:
            return .notification
        case .file:
            return hasFileKey ? .encryptedFile : .file
        case .groupCall:
            return .groupCall
        case .serverText:
            return .teamContent
        case .unsupported:
            // Message types this client does not support are shown as incompatible messages
            return .incompatible
        }
    }
}

extension MessageModelType {
    /// Maps the encrypted message model type back to the original message semantics, making it easier to reuse existing business checks.
    var semanticType: MessageModelType {
        switch self {
        case .encryptedImage:
            return .image
        case .encryptedVideo:
            return .video
        case .encryptedVoice:
            return .voice
        case .encryptedFile:
            return .file
        default:
            return self
        }
    }

    var isImageLike: Bool {
        semanticType == .image
    }

    var isVideoLike: Bool {
        semanticType == .video
    }

    var isVoiceLike: Bool {
        semanticType == .voice
    }

    var isFileLike: Bool {
        semanticType == .file
    }
}

enum MessageSendStatus {
    case pending
    case success
    case failed
}

extension MessageState {
    var sendStatus: MessageSendStatus {
        switch self {
        case .pending:
            return .pending
        case .failed:
            return .failed
        case .success:
            return .success
        }
    }
}

enum MessageOwnerType {
    case `self`
    case other
    case system
}
