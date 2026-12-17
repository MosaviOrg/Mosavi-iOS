//
//  MossApiResponse+Team.swift
//  MOSS
//

/// Team account info
struct TeamInfo: Codable {
    let sessionId: String
    let type: Int
    let createdAt: Int64?
    let updatedAt: Int64?
    let info: [TeamInfoDetail]

    enum CodingKeys: String, CodingKey {
        case sessionId = "session_id"
        case type
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case info
    }
}

struct TeamInfoDetail: Codable {
    let lang: String
    let name: String
    let avatarURL: URL?
    let desc: String?
    let nameColor: String?

    enum CodingKeys: String, CodingKey {
        case lang, name
        case avatarURL = "avatar_url"
        case desc = "description"
        case nameColor = "name_color"
    }
}

/// Conversation messages
struct SessionMessagesData: Codable {
    let sessionId: String
    let type: Int
    let messages: [SessionMessage]

    enum CodingKeys: String, CodingKey {
        case sessionId = "session_id"
        case type
        case messages
    }
}
struct SessionMessage: Codable {
    let seq: Int
    let receivedAt: Int64
    let deletedAt: Int64?
    let event: SessionMessageEvent

    enum CodingKeys: String, CodingKey {
        case seq
        case receivedAt = "received_at"
        case deletedAt = "deleted_at"
        case event
    }
}
struct SessionMessageEvent: Codable {
    let lang: String
    let messageType: Int
    let createdAt: Int64
    let content: String

    enum CodingKeys: String, CodingKey {
        case lang
        case messageType = "message_type"
        case createdAt = "created_at"
        case content
    }
}
