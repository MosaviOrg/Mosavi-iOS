//
//  ChannelChatAction.swift
//  MOSS
//

enum ChannelChatAction: String, Codable {
    /// Channel card delivered (created)
    case createChannel
    /// Channel card delivered (invited to join)
    case addMember
    /// Channel card delivered (joined voluntarily / via external link)
    case memberJoin
    /// Sync channel metadata
    case updateMetadata
    /// Removed from channel (current user)
    case removeMember
    /// Left channel voluntarily (current user)
    case memberQuit
    /// Sync member entry (role/nickname, etc.)
    case updateMember
    /// Current user blacklisted
    case addBlock
    /// Channel transfer request state
    case transferOwner
    /// Channel notification red dot snapshot
    case channelNotification
}
