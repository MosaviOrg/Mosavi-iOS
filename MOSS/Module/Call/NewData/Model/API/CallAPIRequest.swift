//
//  CallAPIRequest.swift
//  MOSS
//

import Foundation
import MossClientDB

/// Request parameters of the create-call API for creating a call.
struct CreateCallParams: Codable {
    /// The peer pubkey for 1v1, the group ID for a group call.
    let conversationID: String
    /// Conversation type the call belongs to.
    let chatType: ChatType
    /// The user name set in the current caller's metadata, for the server to generate the call notification.
    let username: String
    /// The original name set in the group metadata; not encoded for 1v1.
    let groupName: String?
    /// Whether to create a video call.
    let isVideo: Bool
    /// Invitation list when creating a group; not encoded for 1v1.
    var invitees: [String]?

    private enum CodingKeys: String, CodingKey {
        case conversationID = "conversationId"
        case chatType
        case username
        case groupName
        case isVideo
        case invitees
    }
}

/// Call API request body with no business parameters.
struct CallEmptyRequest: Codable {}

/// Group member list invited by the group-invite API.
struct InviteCallParams: Codable {
    /// The user name set in the current inviter's metadata.
    let username: String
    /// The original name set in the current group's metadata.
    let groupName: String?
    /// Pubkeys of the group members selected by the user this time.
    let invitees: [String]
}
