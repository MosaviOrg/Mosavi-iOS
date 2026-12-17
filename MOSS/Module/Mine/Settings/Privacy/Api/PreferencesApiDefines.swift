//
//  PreferencesApiDefines.swift
//  MOSS
//

/// Update user preferences request parameters
struct UserPreferencesUpdateParams: Codable {
    /// Whether confirmation is required when I am invited to a channel
    let requireApproval: Bool
}

/// User preferences response data
struct UserPreferencesResponseData: Codable {
    /// Whether confirmation is required when I am invited to a channel
    let requireApproval: Bool
}
