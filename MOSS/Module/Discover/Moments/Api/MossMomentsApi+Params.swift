//
//  MossMomentsApi+Params.swift
//  MOSS
//

import MossNostrKit

/// Parameters for fetching Moments lists: square, friends' posts, comment list
struct MomentsListParams: Codable {
    let cursor: String
    let direction: MomentsListDirection
    var limit: Int = 20
}

enum MomentsListDirection: String, Codable {
    // New data [5,6,7,8,9]
    case forward
    // Old data [5,4,3,2,1]
    case next
    // Latest data
    case refresh = ""
}

/// Common Event parameters of the Moments API
struct MomentsEventParams: Codable {
    let event: NostrEvent
}

/// Parameters for updating Moments privacy settings
struct MomentsPrivacySettingsParams: Codable {
    var momentsBackgroundUrl: URL?
    var defaultFriendsViewScopeDays: Int?
    var strangersCanViewLastTen: Bool?
}

enum MomentsMessagePageType: String, Codable {
    case new
    case all

    var title: String {
        switch self {
        case .new:
            return "moments_interactions_list_unread_view_title".localized
        case .all:
            return "moments_interactions_list_all_view_title".localized
        }
    }
}
