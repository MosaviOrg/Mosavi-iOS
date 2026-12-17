//
//  GroupChatApiResponse.swift
//  MOSS
//

import MossNostrKit

// MARK: - Member

/// Common server response for group member related data changes
struct GroupChatMemberCommonResponseData: Codable {
    let versionNumber: GroupVersionNumber
    let groupId: String

    let owner: String?
    let metadata: GroupChatMetadata?
    let adminList: [String]?
    let memberList: [GroupChatResponseMemberItem]?
    let genkey: GroupChatEncryptedGenkey?
}

/// Result of updating the admin list
struct GroupChatUpdateAdminResponse: Codable {
    let versionNumber: GroupVersionNumber
    let groupId: String
    /// New admin list
    let adminList: [String]
}

enum GroupChatJoinState: String, Codable {
    /// The user is already in the group; the server returns metadata and genkey info
    case joined
    /// The user is not in the group and no review is needed; the server returns genkey info, and the submit-genkey API must be called next
    case pending
    /// The user is not in the group and review is needed; the server returns no further info
    case applied
}
/// Result of an outsider applying to join a group
struct GroupChatJoinMemberResponse: Codable {
    let state: GroupChatJoinState

    /// Version info, optional
    let versionNumber: GroupVersionNumber?
    let groupId: String?
    /// Encrypted group key info, optional
    let genkey: GroupChatEncryptedGenkey?

    let metadata: GroupChatMetadata?
    let owner: String?
    let adminList: [String]?
}

// MARK: - Group Info List

/// Data returned by the GroupChatGenkeyList API
struct GroupChatGenkeyListResponse: Codable {
    /// Index for the next request; absent when the last page has been reached
    let index: String?
    /// Returned in descending update time order; full paginated data diffed between genkeyVer versions
    /// Includes the encryptedKey of new groups that do not exist locally
    let genkeyList: [GroupChatGenkeyInfo]
}

/// Data returned by the GroupChatMetadataList API
struct GroupChatMetadataListResponse: Codable {
    /// Index for the next request; absent when the last page has been reached
    let index: String?
    // Latest messages with differences; an empty array if the ver passed by the client is the latest
    let metadataList: [Info]

    struct Info: Codable {
        let groupId: String
        // Version numbers of each type
        let versionNumber: GroupVersionNumber
        // Sent only when changed: the owner's public key
        let owner: String
        // Sent only when changed
        let metadata: GroupChatMetadata
        // Sent only when changed: public key of each admin (excluding the owner)
        let adminList: [String]
    }
}

/// Data returned by the GroupChatMemberList API
struct GroupChatMemberListResponse: Codable {
    /// Index for the next request; absent when the last page has been reached
    let index: String?
    /// Latest member changes with differences; an empty array if the memberVer passed by the client is the latest
    let memberList: [GroupChatMemberListInfo]
}

/// Data returned by the Group LatestGenkeyList API
struct GroupChatLatestGenkeyListResponse: Codable {
    struct Item: Codable {
        let groupId: String
        let encryptedKey: String
        let encryptPubkey: String
        let genkeyVer: Int
        let metadataEvent: GiftWrapEvent
        let metadataEncryptedKey: String
        let metadataEncryptPubkey: String
    }

    /// Latest genkey info of all groups of this user
    let genkeyList: [Item]
}

// MARK: - Group Operations

/// Result of creating a group
struct GroupChatCreateResponse: Codable {
    let versionNumber: GroupVersionNumber
    let groupId: String
    let owner: String
    let metadata: GroupChatMetadata
    let memberList: [GroupChatResponseMemberItem]
    let adminList: [String]
    let genkey: GroupChatEncryptedGenkey
}

/// Result of owner/admin modifying group info
struct GroupChatUpdateMetadataResponse: Codable {
    let versionNumber: GroupVersionNumber
    let groupId: String
    let metadata: GroupChatMetadata
}

/// Data returned by the Group dissolve API by the owner
struct GroupChatDisbandResponse: Codable {
    let groupId: String
    let versionNumber: GroupVersionNumber
    let owner: String
    let disbanded: Bool
    let disbandedAt: Int64
}

/// Data returned by the Group Upgrade API
struct GroupChatUpgradeResponse: Codable {
    /// Upgrade result
    enum UpgradeResult: String, Codable {
        case success
        case partialSuccess = "partial_success"
        case failed
    }
    let upgradeResult: UpgradeResult
    let successList: [String]?
    let failedList: [String]?
}

/// Data returned by the Group Genkey update API
struct GroupChatUpdateGenkeyResponse: Codable {
    let versionNumber: GroupVersionNumber
    let groupId: String
    let owner: String
    let metadata: GroupChatMetadata
    let genkey: GroupChatEncryptedGenkey
}

// MARK: - Change Owner

/// Group owner transfer status
enum GroupChatChangeOwnerStatus: String, Codable {
    case pending    // Waiting for the other party to confirm
    case expired    // Expired
    case accepted   // Accepted by the other party
    case rejected   // Rejected by the other party
    case canceled   // Cancelled by the owner
}

/// Response after the owner initiates a group transfer
struct GroupChatApplyChangeOwnerResponse: Codable {
    let groupId: String
    let applyId: String
    let targetPubkey: String
    let expiredAt: Int64
    let status: GroupChatChangeOwnerStatus
}

/// Response after a group transfer is accepted
typealias GroupChatChangeOwnerResponse = GroupChatMemberCommonResponseData

// MARK: - JoinRequest

/// Data returned by the JoinRequestList API
struct GroupJoinRequestListResponse: Codable {
    let page: Int
    let pageSize: Int
    let hasMore: Bool
    let list: [Info]

    struct Info: Codable {
        let groupId: String
        let applicantPubkey: String
        let applicationAt: Int
    }
}

// MARK: - Sync
/// Result of syncing group data
struct GroupChatSyncResponseData: Codable {
    let versionNumber: GroupVersionNumber
    let groupId: String
    let genkeyList: [GroupChatGenkeyInfo]?
    let owner: String?
    let metadata: GroupChatMetadata?
    let adminList: [String]?
    let memberList: [GroupChatMemberListInfo]?
}

// MARK: - Group Notice

enum GroupChatNoticeType: String, Codable {
    case ownerTransfer = "owner_transfer"
}

enum GroupChatNoticeStatus: String, Codable {
    case pending
    case accepted
    case rejected
    case canceled
    case expired
}

struct GroupChatNoticeListResponse: Codable {
    let notices: [Notice]

    struct Notice: Codable {
        let noticeId: String
        let noticeType: GroupChatNoticeType
        let content: GroupChatNoticeContent
    }
}

struct GroupChatNoticeContent: Codable {
    let groupId: String
    let applyId: String
    let fromOwnerPubkey: String
    let toOwnerPubkey: String
    let status: GroupChatNoticeStatus
    let createdAt: Int64
    let expiredAt: Int64
}

struct GroupChatNoticeDeleteResponse: Codable {
    let deletedCount: Int
}
