//
//  ChannelApiBase.swift
//  MOSS
//

import Foundation

/// Channel member role (API layer)
enum ChannelApiMemberRole: String, Codable {
    case owner
    case admin
    case member
}
