//
//  GroupServiceError.swift
//  MOSS
//

enum GroupServiceError: LocalizedError {
    case chatNotFound
    case groupNotFound
    case memberNotFound
    case keyNotFound
    case invalidInput
    case botPubkeyNotFound
    case clientKeyNotFound
    case addMemberEmpty
    case serviceNotAvailable
    case invalidResponseData

    case invalidGenkey
    case decryptGenkey

    var errorDescription: String? {
        switch self {
        case .chatNotFound:
            return "Chat not found"
        case .groupNotFound:
            return "Group not found"
        case .memberNotFound:
            return "Member not found"
        case .keyNotFound:
            return "Key not found"
        case .invalidInput:
            return "Invalid input"
        case .botPubkeyNotFound:
            return "Bot pubkey not found"
        case .clientKeyNotFound:
            return "Client key not found"
        case .addMemberEmpty:
            return "No members to add"
        case .serviceNotAvailable:
            return "Service not available"
        case .invalidGenkey:
            return "Invalid group genkey"
        case .decryptGenkey:
            return "Failed to decrypt group genkey"
        case .invalidResponseData:
            return "Invalid response data"
        }
    }
}
