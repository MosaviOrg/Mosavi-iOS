//
//  ChatMsgSendService+Defines.swift
//  MOSS
//

enum ChatMsgSendSerivceError: LocalizedError {
    /// The current user has no key pair
    case noKeyPair
    /// Invalid chat conversation
    case invalidChat
    /// Invalid event
    case invalidEvent
    /// Invalid input parameters
    case inputError
    /// Invalid media file
    case invalidMedia
    /// Media compression or upload failed
    case compressOrUploadFailed

    var errorDescription: String? {
        switch self {
        case .noKeyPair:
            return "No key pair found"
        case .invalidChat:
            return "Invalid chat session"
        case .invalidEvent:
            return "Invalid event"
        case .inputError:
            return "Input parameter error"
        case .invalidMedia:
            return "Invalid media file"
        case .compressOrUploadFailed:
            return "Media compress or upload failed"
        }
    }
}

extension Notification.Name {

    /// Notification when a chat message is sent successfully.
    /// - Object: message id
    static var chatMessageDidSend = Notification.Name("chatMessageDidSend")
}
