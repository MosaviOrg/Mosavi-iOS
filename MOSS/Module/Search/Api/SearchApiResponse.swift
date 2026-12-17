//
//  SearchApiResponse.swift
//  MOSS
//

/// Aggregated search response data
struct SearchAggregateResponseData: Codable {
    let unjoinedChannelList: [SearchChannelItem]
}

/// Paged channel search response data
struct SearchChannelsPageResponseData: Codable {
    let page: Int
    let pageSize: Int
    let hasMore: Bool
    let list: [SearchChannelItem]
}

/// Unjoined channel search result item
struct SearchChannelItem: Codable {
    let channelId: String
    let name: String
    let avatar: String?
    let memberCount: Int
    let matchedHighlights: [SearchHighlight]
}

/// Channel member search response data
struct SearchChannelMembersResponseData: Codable {
    let page: Int
    let pageSize: Int
    let hasMore: Bool
    let list: [SearchChannelMemberItem]
}

/// Channel member search result item
struct SearchChannelMemberItem: Codable {
    let pubkey: String
    let role: ChannelApiMemberRole
    let isHidden: Bool
    let alias: String
    let name: String
    let avatar: String
    let matchedHighlights: [SearchHighlight]
}

/// Channel blocklist search response data
struct SearchChannelBlacklistResponseData: Codable {
    let page: Int
    let pageSize: Int
    let hasMore: Bool
    let list: [SearchChannelBlacklistItem]
}

/// Channel blocklist search result item
struct SearchChannelBlacklistItem: Codable {
    let pubkey: String
    let name: String
    let avatar: String
    let blockedAt: Int64
    let matchedHighlights: [SearchHighlight]
}
