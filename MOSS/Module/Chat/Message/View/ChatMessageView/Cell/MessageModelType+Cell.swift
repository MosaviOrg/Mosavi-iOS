//
//  MessageModelType+Cell.swift
//  MOSS
//

extension MessageModelType {
    var cellClass: ChatMessageBaseCell.Type {
        switch self {
        case .text:
            return ChatMessageTextCell.self
        case .image:
            return ChatMessageImageCell.self
        case .video:
            return ChatMessageVideoCell.self
        case .encryptedImage:
            return ChatMessageEncryptedImageCell.self
        case .encryptedVideo:
            return ChatMessageEncryptedVideoCell.self
        case .contact:
            return ChatMessageContactCell.self
        case .groupCard:
            return ChatMessageGroupCardCell.self
        case .channelCard:
            return ChatMessageChannelCardCell.self
        case .voice:
            return ChatMessageVoiceCell.self
        case .encryptedVoice:
            return ChatMessageEncryptedVoiceCell.self
        case .dmCall:
            return ChatMessagePrivateCallCell.self
        case .recall:
            return ChatMessageRecallCell.self
        case .notification:
            return ChatMessageNotificationCell.self
        case .date:
            return ChatMessageDateCell.self
        case .file:
            return ChatMessageFileCell.self
        case .encryptedFile:
            return ChatMessageEncryptedFileCell.self
        case .groupCall:
            return ChatMessageGroupCallCell.self
        case .teamContent:
            return ChatMessageTeamContentCell.self
        case .incompatible:
            return ChatMessageIncompatibleCell.self
        }
    }

    var cellIdentifier: String {
        return cellClass.cellIdentifier
    }
}
