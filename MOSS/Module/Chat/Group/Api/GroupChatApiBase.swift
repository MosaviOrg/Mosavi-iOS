//
//  GroupChatApiBase.swift
//  MOSS
//

/// Group member action type
import MossClientDB

enum GroupMemberAction: String, Codable {
    case join           // Join the group
    case left           // Leave the group
    case aliasRename    // Change my group nickname
    case change         // Member info changed
}

/// Version info
struct GroupVersionNumber: Codable {
    let memberVer: Int
    let genkeyVer: Int
    let metadataVer: Int
}

/// Common group member info
struct GroupChatResponseMemberItem: Codable {
    let sortId: Int
    let pubkey: String
    let alias: String?
}

/// Common group genkey info
struct GroupChatGenkeyInfo: Codable {
    let groupId: String
    let encryptedKey: String
    let encryptPubkey: String
    let genkeyVer: Int
}

struct GroupChatMemberListInfo: Codable {
    enum Status: String, Codable {
        /// A member joins/leaves on their own: memberVer+1 but the genKey does not change
        /// This status lets admins decide whether to rotate the key
        case unhandled
    }

    let groupId: String
    /// Latest memberVer of the group
    let memberVer: Int
    /// Member pubkey
    let pubkey: String
    /// Member sort order
    let sortId: Int
    /// Member role: null means regular member, "admin" means admin, "owner" means owner
    let role: String?
    /// Member action
    let action: GroupMemberAction
    /// Member group nickname, returned only when changed
    let alias: String?
    /// Member list status
    let status: Status?
}

/// Metadata structure shared by client and server for groups
struct GroupChatMetadata: Codable {
    // "encryptedMetadata": [
    //     ["name", "Big group with up to many people☺️🙃😘🥰😍😌"],
    //     ["picture", "https://"],
    //     ["notice", ""]
    // ],
    /// Metadata key-value pairs encrypted with genkey; the first element is the key, the second is the value
    let encryptedMetadata: [[String]]
    let requireReview: Bool
    let disbanded: Bool
    /// Version string such as "x.y.z"
    let version: String?
    let metadataEncryptPubkey: String
    let createdAt: Int64
    let burnAfterRead: BurnAfterReadTTLContent?
}

struct GroupChatMetadataForUpdateGenkey: Codable {
    var encryptedMetadata: [[String]]
    var metadataEncryptPubkey: String
    var encryptedGenkeyWithClientKey: String?
}

/// Common genkey info of a group
struct GroupChatEncryptedGenkey: Codable {
    let encryptedKey: String
    let encryptPubkey: String
}

/// Encrypted genkey of a group member
struct GroupChatMemberEncryptedGenkey: Codable {
    enum Action: String, Codable {
        case add
        case remove
    }

    var pubkey: String
    var encryptedKey: String
    /// Use add when adding a member and remove when removing one; not needed when creating a group
    var action: Action?

    /// {pubkey: "...", encryptedKey: "", action: "add"/"remove"}
    /// to json string ->
    /// {"pubkey": "...", "action": "add"/"remove"}
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        if !pubkey.isEmpty { try container.encode(pubkey, forKey: .pubkey) }
        // If encryptedKey is empty, do not encode this field; this happens when action is remove
        if !encryptedKey.isEmpty { try container.encode(encryptedKey, forKey: .encryptedKey) }
        if let action = action { try container.encode(action, forKey: .action) }
    }
}

/// Group metadata parameters, used by group create, upgrade and other APIs
struct GroupChatApiMetadataParams: Codable {
    var name: String?
    var picture: String?
    var notice: String?
    var requireReview: Bool?
    /// Genkey encrypted with the client key
    var encryptedGenkeyWithClientKey: String?
    /// Pubkey used to encrypt metadata
    var metadataEncryptPubkey: String
}

enum GroupChatJoinGroupResult {
    /// Joined the group successfully
    case success
    /// The group has review enabled
    case requireReview
    /// The QR code has expired
    case invalid
    /// The group member limit is exceeded
    case memberLimitExceeded
}

struct GetBotPubkeyResponseData: Codable {
    let nostrPubkey: String
}
