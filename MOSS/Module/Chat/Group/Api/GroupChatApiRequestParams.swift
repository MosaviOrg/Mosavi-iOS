//
//  GroupChatApiRequestParams.swift
//  MOSS
//

// MARK: - Group Operations

/// Group creation API request parameters
import MossClientDB

struct GroupChatCreateParams: Codable {
    var seed: String
    var genPubkey: String
    var memberGenkeyList: [GroupChatMemberEncryptedGenkey]
    var metadata: GroupChatApiMetadataParams
    /// List of NostrEvent JSON strings
    var eventList: [String]
}

/// Update group metadata, API request parameters
struct GroupChatUpdateMetadataRequestParams: Codable {
    var versionNumber: GroupVersionNumber
    var name: String?
    var picture: String?
    var notice: String?
    /// Whether review is enabled
    var requireReview: Bool?
    var burnAfterRead: BurnAfterReadTTLContent?
    /// Required when requireReview is false
    var encryptedGenkeyWithClientKey: String?
    /// Pubkey used to encrypt metadata
    var metadataEncryptPubkey: String
    var eventList: [String]
}

/// Group upgrade API parameters
struct GroupChatUpgradeRequestParams: Codable {
    let groupList: [GroupInfo]

    struct MetadataUpgradeParams: Codable {
        var name: String?
        var picture: String?
        var notice: String?
        var requireReview: Bool?
        /// Pubkey used to encrypt metadata
        var metadataEncryptPubkey: String
        var isDisbanded: Bool
        var createdAt: Int64
    }

    struct GroupInfo: Codable {
        let groupId: String
        let seed: String
        let metadata: MetadataUpgradeParams
        let genkeyVer: Int
    }
}

/// Update group nickname API parameters
struct GroupChatUpdateMemberAliasRequestParams: Codable {
    let versionNumber: GroupVersionNumber
    let alias: String
}

/// Dissolve group request parameters
struct GroupChatDisbandRequestParams: Codable {
    var versionNumber: GroupVersionNumber
    var eventList: [String]
}

/// Group genkey update request parameters
struct GroupChatUpdateGenkeyRequestParams: Codable {
    var versionNumber: GroupVersionNumber
    var genPubkey: String
    var memberGenkeyList: [GroupChatMemberEncryptedGenkey]
    var metadata: GroupChatMetadataForUpdateGenkey
}

/// Owner-initiated group transfer request parameters
struct GroupChatChangeOwnerRequestParams: Codable {
    let versionNumber: GroupVersionNumber
    let targetPubkey: String
    let ownerSig: String
    let createdAt: Int64
}

/// Owner transfer handling (cancel, accept, reject) request parameters
struct GroupChatChangeOwnerActionRequestParams: Codable {
    enum Action: String, Codable {
        case accept
        case reject
        case cancel
    }
    let versionNumber: GroupVersionNumber
    let action: Action

    // Only when Action=accepted, the request must include the genPubkey, memberGenkeyList and other parameters below
    var genPubkey: String?
    var memberGenkeyList: [GroupChatMemberEncryptedGenkey]?
    var metadata: GroupChatMetadataForUpdateGenkey?
    var eventList: [String]?
}

// MARK: - List

/// Request parameters for getting group genkey / metadata / member lists
struct GroupChatPaginatedRequestParams: Codable {
    /// Request ID, identifies consecutive paginated requests
    let requestId: String
    /// Page index; omit to get the first page
    let index: String?
    /// Group info, required for the first page and optional for later pages
    let groupList: [GroupInfo]?

    struct GroupInfo: Codable {
        let groupId: String
        let versionNumber: GroupVersionNumber
    }
}

// MARK: - Apply

/// Group join application request parameters
struct GroupJoinRequestListRequestParams: Codable {
    let groupId: String
    let page: Int
    let pageSize: Int
}

/// Handle group join application request parameters
struct GroupJoinRequestHandleRequestParams: Codable {
    var versionNumber: GroupVersionNumber
    var genPubkey: String?
    var rejectList: [String]
    var memberGenkeyList: [GroupChatMemberEncryptedGenkey]
    var metadata: GroupChatMetadataForUpdateGenkey?
    var eventList: [String]
}

// MARK: - Member/Admin

/// Update admin list request parameters
struct GroupChatUpdateAdminRequestParams: Codable {
    var versionNumber: GroupVersionNumber
    var adminList: [String]
    var eventList: [String]
}

/// Update member list request parameters
struct GroupChatUpdateMemberRequestParams: Codable {
    var versionNumber: GroupVersionNumber
    var genPubkey: String
    var memberGenkeyList: [GroupChatMemberEncryptedGenkey]
    var metadata: GroupChatMetadataForUpdateGenkey
    var eventList: [String]
}

/// Invite members request parameters
struct GroupChatInviteMemberRequestParams: Codable {
    var versionNumber: GroupVersionNumber
    var genPubkey: String
    var inviteeGenkeyList: [GroupChatMemberEncryptedGenkey]
    var eventList: [String]
}

/// Apply to join group request parameters
struct GroupChatJoinRequestParams: Codable {
    var sharedPubkey: String
    var createdAt: Int64
    var version: String
    var sig: String
}

/// Request parameters for submitting the encrypted genkey when joining a group
struct GroupChatJoinGenkeyRequestParams: Codable {
    var versionNumber: GroupVersionNumber
    var genPubkey: String
    var memberGenkey: GroupChatMemberEncryptedGenkey
    var eventList: [String]
}

/// Leave group request parameters
struct GroupChatLeaveGroupRequestParams: Codable {
    var versionNumber: GroupVersionNumber
    var eventList: [String]
    // Required when an admin leaves
    var genPubkey: String?
    var memberGenkeyList: [GroupChatMemberEncryptedGenkey]?
    var metadata: GroupChatMetadataForUpdateGenkey?
}

// MARK: - Notice

/// Group notification deletion request parameters
struct GroupChatNoticeDeleteRequestParams: Codable {
    /// List of notification IDs to delete. An empty array clears all notifications of the current user
    var noticeIds: [String]
}
