//
//  ChannelApiMemberResponse.swift
//  MOSS
//

/// Channel member state within the channel (API layer)
enum ChannelApiMemberState: String, Codable {
    case joined
    case blocked
    case left
    case removed
}

/// Channel member info (API layer)
struct ChannelApiMember: Codable {
    let channelId: String
    let pubkey: String
    let role: ChannelApiMemberRole
    let state: ChannelApiMemberState?
    let isHidden: Bool
    let joinedAt: Int64
    let alias: String
    let updatedAt: Int64
    let name: String?
    let avatar: String?

    /// Compatible with member data whose state is null or missing in scenarios other than the my-channel-list API.
    var normalizedState: ChannelApiMemberState {
        state ?? .joined
    }
}

/// Channel-level state entry of an address book contact
struct ChannelContactEntry: Codable {
    let pubkey: String
    let requireApproval: Bool
    let isBlocked: Bool
    let alreadyMember: Bool
}

/// Failed item of member operations (invite / remove member / add admin / remove admin / blacklist)
struct ChannelMemberActionFailedItem: Codable {
    let pubkey: String
    /// Failure reason; depending on the API scenario it may currently be:
    /// - invite: isBlocked / already_member / capacity_exceeded
    /// - remove member: not_in_channel / self / insufficient_permission
    /// - admin: not_in_channel
    /// - blacklist: already_blocked / self / insufficient_permission
    let reason: String
}

/// Invite members response data
struct ChannelInviteMembersResponseData: Codable {
    let metadata: ChannelApiMetadata
    let succeeded: [String]
    let failed: [ChannelMemberActionFailedItem]
}

/// Leave channel response data
struct ChannelQuitResponseData: Codable {
    let metadata: ChannelApiMetadata
}

/// Remove members response data
struct ChannelRemoveMembersResponseData: Codable {
    let metadata: ChannelApiMetadata
    let succeeded: [String]
    let failed: [ChannelMemberActionFailedItem]
}

/// Add admins response data
struct ChannelAddAdminsResponseData: Codable {
    let succeeded: [String]
    let failed: [ChannelMemberActionFailedItem]
}

/// Remove admins response data
struct ChannelRemoveAdminsResponseData: Codable {
    let succeeded: [String]
    let failed: [ChannelMemberActionFailedItem]
}

/// Add to blacklist response data
struct ChannelAddBlacklistResponseData: Codable {
    let succeeded: [String]
    let failed: [ChannelMemberActionFailedItem]
}

/// Channel blacklist user
struct ChannelBlacklistUser: Codable {
    let pubkey: String
    let name: String
    let avatar: String
}

/// Query blacklist response data
struct ChannelBlacklistListResponseData: Codable {
    let list: [ChannelBlacklistUser]
    let limit: Int
    let hasMore: Bool
    let nextCursor: String?
}

/// Channel owner transfer state
enum ChannelTransferOwnerStatus: String, Codable {
    case pending
    case accepted
    case rejected
    case canceled
    case expired
}

/// Channel owner transfer response data
struct ChannelTransferOwnerResponseData: Codable {
    let channelId: String
    let applyId: String
    let targetPubkey: String
    let expiredAt: Int64
    let status: ChannelTransferOwnerStatus
}

/// Member list response data
struct ChannelMemberListResponseData: Codable {
    let memberList: [ChannelApiMember]
    let limit: Int
    let hasMore: Bool
    let nextCursor: String?
}

/// Channel-level features response data
struct ChannelContactListResponseData: Codable {
    let list: [ChannelContactEntry]
}
