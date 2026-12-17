//
//  ChannelApiMetadataResponse.swift
//  MOSS
//

import Foundation

/// Channel metadata (API layer)
struct ChannelApiMetadata: Codable {
    let channelId: String
    let name: String
    let description: String?
    let avatar: String?
    let announcement: String?
    let memberCount: Int
    let publicSearchEnabled: Bool
    let allMuted: Bool
    let disbanded: Bool
    let createdAt: Int64
    let updatedAt: Int64
    /// Public invite link code (the full URL is composed by the client)
    let linkCode: String

    var avatarURL: URL? {
        guard let avatar, !avatar.trimmed.isEmpty else {
            return nil
        }
        return URL(string: avatar)
    }
}

/// Channel object (metadata + owner/admin subset)
struct ChannelApiData: Codable {
    let metadata: ChannelApiMetadata
    let memberList: [ChannelApiMember]
}

/// Create channel response data
typealias ChannelCreateResponse = ChannelApiData

/// Edit channel info response data
typealias ChannelUpdateResponse = ChannelApiData

/// Join channel response data
typealias ChannelJoinResponse = ChannelApiData

/// Get channel info response data
struct ChannelGetResponseData: Codable {
    let metadata: ChannelApiMetadata
}

/// Dissolve channel response data
typealias ChannelDisbandResponseData = ChannelGetResponseData

/// My channel list response data
struct ChannelMyListResponseData: Codable {
    let page: Int
    let pageSize: Int
    let hasMore: Bool
    /// Maximum update time of the current user's channel list, used as the next sync `since`.
    let maxUpdatedAt: Int64?
    let metadataList: [ChannelApiMetadata]
    let memberList: [ChannelApiMember]
}
