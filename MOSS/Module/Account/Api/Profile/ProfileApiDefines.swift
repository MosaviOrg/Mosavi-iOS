//
//  ProfileApiDefines.swift
//  MOSS
//

import MossNostrKit

/// Create/update user profile request parameters
struct UserProfileRequestParams: Codable {
    /// The kind=0 user metadata event signed by the client
    let metadata: NostrEvent
}
