//
//  GroupChatAction.swift
//  MOSS
//

enum GroupChatAction: String, Codable {
    // ↓↓↓ Operations ↓↓↓

    /// Create a group chat
    case create
    /// Update group chat metadata
    case updateMetadata
    /// Group genkey upgrade (in specific scenarios, e.g. after a member leaves and an admin receives the leave notification and calls the group genkey upgrade API, this Action is pushed to other members)
    case genkeyUpdate
    /// A member changes their own group nickname
    case updateAlias
    /// Dissolve a group chat
    case disbandGroup

    // ↓↓↓ Members ↓↓↓

    /// Admin adds members
    case addMember
    /// Admin removes members
    case removeMember
    /// A regular member invites others, who join the group chat without review
    case memberInviteNoReview
    /// Join on one's own (group without review)
    case memberJoin
    /// Owner/admin accepts a member's request to join the group chat
    case acceptJoinRequest
    /// Owner adds admins
    case addAdmin
    /// Owner removes admins
    case removeAdmin
    /// A member leaves on their own
    case memberQuit
    /// Initiate an owner transfer request
    case applyOwner
    /// Transfer ownership
    case changeOwner

    // ↓↓↓ Group applications ↓↓↓

    /// Update group application info
    case updateApplyInfo
    /// Fully update group application info
    case updateApplyInfoList

    // ↓↓↓ Group notifications ↓↓↓

    /// Group notification
    case groupNotification
}
