//
//  ChannelApiMemberRequest.swift
//  MOSS
//

import MossNostrKit

/// Join channel request parameters
struct ChannelJoinRequestParams: Codable {
    /// Whether to join in invisible mode
    let isHidden: Bool
}

/// Update my nickname in the channel request parameters
struct ChannelUpdateMyAliasRequestParams: Codable {
    let alias: String
}

/// Leave invisible mode in the channel request parameters
struct ChannelDisableMyHiddenRequestParams: Codable {
    /// The API only supports leaving invisible mode for now; always pass false.
    let isHidden: Bool

    init() {
        isHidden = false
    }
}

/// Query channel-level features of address book contacts request parameters
struct ChannelContactListRequestParams: Codable {
    /// Public key list of the current user's address book (<= 6000)
    let pubkeys: [String]
}

/// Invite members request parameters
struct ChannelInviteMembersRequestParams: Codable {
    /// Public keys of invitees (batch)
    let pubkeys: [String]
    /// DM events only for members who enabled approval (may be empty)
    let eventList: [NostrEvent]
}

/// Remove members request parameters
struct ChannelRemoveMembersRequestParams: Codable {
    /// Public keys of members to remove (batch)
    let pubkeys: [String]
}

/// Add admins request parameters
struct ChannelAddAdminsRequestParams: Codable {
    /// Public keys of admins to add (batch)
    let pubkeys: [String]
}

/// Remove admins request parameters
struct ChannelRemoveAdminsRequestParams: Codable {
    /// Public keys of admins to remove (batch)
    let pubkeys: [String]
}

/// Add to channel blacklist request parameters
struct ChannelAddBlacklistRequestParams: Codable {
    /// Public keys of users to blacklist (batch)
    let pubkeys: [String]
}

/// Remove from channel blacklist request parameters
struct ChannelRemoveBlacklistRequestParams: Codable {
    /// Public keys of users to remove from the blacklist (batch)
    let pubkeys: [String]
}

/// Initiate channel owner transfer request parameters
struct ChannelTransferOwnerRequestParams: Codable {
    /// Public key of the transferee
    let targetPubkey: String
}

/// Handle channel owner transfer request parameters
struct ChannelTransferOwnerActionRequestParams: Codable {
    enum Action: String, Codable {
        case accept
        case reject
        case cancel
    }

    let action: Action
}

/// Channel member list role filter
enum ChannelMemberListRole: String, Codable {
    case owner
    case admin
    case member
    case all
}

/// Channel member list visibility filter
enum ChannelMemberListMode: String, Codable {
    /// Invisible members only
    case hiddenOnly = "hidden_only"
    /// Non-invisible members only
    case nonHidden = "non_hidden"
}

/// Query channel member list request parameters
struct ChannelMemberListRequestParams {
    var role: ChannelMemberListRole
    var mode: ChannelMemberListMode?
    /// Pagination cursor (omit for the first request, then pass nextCursor)
    var cursor: String?
    /// Page size (default 20)
    var limit: Int?

    init(
        role: ChannelMemberListRole,
        mode: ChannelMemberListMode? = nil,
        cursor: String? = nil,
        limit: Int? = 20
    ) {
        self.role = role
        self.mode = mode
        self.cursor = cursor
        self.limit = limit
    }

    var queryParameters: [String: Any] {
        var params: [String: Any] = [
            "role": role.rawValue
        ]
        if let mode {
            params["mode"] = mode.rawValue
        }
        if let cursor, !cursor.isEmpty {
            params["cursor"] = cursor
        }
        if let limit {
            params["limit"] = limit
        }
        return params
    }
}

/// Query channel blacklist request parameters
struct ChannelBlacklistListRequestParams {
    /// Pagination cursor (omit for the first request, then pass nextCursor)
    var cursor: String?
    /// Page size (default 20)
    var limit: Int?

    init(
        cursor: String? = nil,
        limit: Int? = 20
    ) {
        self.cursor = cursor
        self.limit = limit
    }

    var queryParameters: [String: Any] {
        var params: [String: Any] = [:]
        if let cursor, !cursor.isEmpty {
            params["cursor"] = cursor
        }
        if let limit {
            params["limit"] = limit
        }
        return params
    }
}
