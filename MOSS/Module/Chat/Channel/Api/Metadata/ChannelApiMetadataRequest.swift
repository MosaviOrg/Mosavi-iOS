//
//  ChannelApiMetadataRequest.swift
//  MOSS
//

import Foundation
import MossNostrKit

/// Create channel request parameters
struct ChannelCreateRequestParams: Codable {
    let metadata: Metadata

    struct Metadata: Codable {
        /// Channel name (required)
        let name: String
        /// Channel description (optional)
        let description: String?
        /// Channel avatar URL (optional)
        let avatar: URL?
    }
}

/// Edit channel info request parameters
struct ChannelUpdateRequestParams: Codable {
    let name: String?
    let description: String?
    let avatar: URL?
    /// Pass an empty string to delete the announcement
    let announcement: String?
    /// Whether the channel can be searched (optional)
    let publicSearchEnabled: Bool?
    /// Whether all members are muted in the channel (optional)
    let allMuted: Bool?
    /// Announcement message event built and signed by the client when publishing/editing an announcement (omitted when clearing it)
    let eventList: [NostrEvent]?

    init(
        name: String? = nil,
        description: String? = nil,
        avatar: URL? = nil,
        announcement: String? = nil,
        publicSearchEnabled: Bool? = nil,
        allMuted: Bool? = nil,
        eventList: [NostrEvent]? = nil
    ) {
        self.name = name
        self.description = description
        self.avatar = avatar
        self.announcement = announcement
        self.publicSearchEnabled = publicSearchEnabled
        self.allMuted = allMuted
        self.eventList = eventList
    }
}

/// My channel list request parameters
struct ChannelMyListRequestParams {
    /// Server timestamp of the last sync; pass 0 for the first sync
    var since: Int64?
    /// Page number starts from 1
    var page: Int
    /// Defaults to 100
    var pageSize: Int

    init(
        since: Int64? = nil,
        page: Int = 1,
        pageSize: Int = 100
    ) {
        self.since = since
        self.page = page
        self.pageSize = pageSize
    }

    var queryParameters: [String: Any] {
        var params: [String: Any] = [
            "page": page,
            "pageSize": pageSize
        ]
        if let since {
            params["since"] = since
        }
        return params
    }
}
