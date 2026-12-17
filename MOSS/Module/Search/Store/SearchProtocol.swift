//
//  SearchProtocol.swift
//  MOSS
//

import MossClientDB
import Foundation
import MossNostrKit

/// Protocol for the context data of a search hit.
///
/// Carries supplementary info such as contact relationships, group members, channel members, and member/blocklist items returned by the API.
protocol SearchUserProtocol {}

extension ContactEntity: SearchUserProtocol {}
extension GroupMemberEntity: SearchUserProtocol {}
extension ChannelMemberEntity: SearchUserProtocol {}
/// Channel member, search API
extension SearchChannelMemberItem: SearchUserProtocol {}
/// Channel blocklist member, search API
extension SearchChannelBlacklistItem: SearchUserProtocol {}

/// Protocol for the subject of a search result display.
///
/// Provides a unified conversation type, conversation ID, name and avatar for data from different sources such as contacts, groups, channels, team accounts and remote search items.
protocol SearchMetadataProtocol {
    var chatType: ChatType { get }
    var chatId: String { get }
    var searchName: String { get }
    var searchAvatarURL: URL? { get }
}

extension UserMetadataEntity: SearchMetadataProtocol {
    var chatType: ChatType {
        .dm
    }

    var chatId: String {
        return pubkey
    }

    var searchName: String {
        return aliasUserName
    }

    var searchAvatarURL: URL? {
        return pictureURL
    }
}

extension GroupMetadataEntity: SearchMetadataProtocol {
    var chatType: ChatType {
        .group
    }

    var chatId: String {
        return id
    }

    var searchName: String {
        return groupName
    }

    var searchAvatarURL: URL? {
        return avatarURL
    }
}

extension ServerMetadataEntity: SearchMetadataProtocol {
    var chatType: ChatType {
        switch type {
        case .team:
            return .team
        }
    }

    var chatId: String {
        return id
    }

    var searchName: String {
        return name
    }

    var searchAvatarURL: URL? {
        return avatarURL
    }
}

extension ChannelMetadataEntity: SearchMetadataProtocol {
    var chatType: ChatType {
        .channel
    }

    var chatId: String {
        return id
    }

    var searchName: String {
        return channelName
    }

    var searchAvatarURL: URL? {
        return avatarURL
    }
}

extension SearchChannelItem: SearchMetadataProtocol {
    var chatType: ChatType {
        .channel
    }

    var chatId: String {
        return channelId
    }

    var searchName: String {
        return name
    }

    var searchAvatarURL: URL? {
        guard let avatar, !avatar.isEmpty else {
            return nil
        }
        return URL(string: avatar)
    }

    var nameSearchRange: NSRange? {
        guard let range = matchedHighlights.first(where: { $0.field == .name })?.ranges.first else {
            return nil
        }
        return range.nsRange(in: name)
    }
}

extension SearchChannelMemberItem: SearchMetadataProtocol {
    var chatType: ChatType {
        .dm
    }

    var chatId: String {
        return pubkey
    }

    var searchName: String {
        return name
    }

    var searchAvatarURL: URL? {
        return URL(string: avatar)
    }

    var nameSearchRange: NSRange? {
        return firstSearchRange(field: .name, text: name)
    }

    var aliasSearchRange: NSRange? {
        return firstSearchRange(field: .alias, text: alias)
    }

    private func firstSearchRange(
        field: SearchHighlightField,
        text: String
    ) -> NSRange? {
        guard let range = matchedHighlights.first(where: { $0.field == field })?.ranges.first else {
            return nil
        }
        return range.nsRange(in: text)
    }
}

extension SearchChannelBlacklistItem: SearchMetadataProtocol {
    var chatType: ChatType {
        .dm
    }

    var chatId: String {
        return pubkey
    }

    var searchName: String {
        return name
    }

    var searchAvatarURL: URL? {
        return URL(string: avatar)
    }

    var nameSearchRange: NSRange? {
        guard let range = matchedHighlights.first(where: { $0.field == .name })?.ranges.first else {
            return nil
        }
        return range.nsRange(in: name)
    }
}

private extension SearchHighlightRange {
    func nsRange(in text: String) -> NSRange? {
        guard start >= 0, end >= start else {
            return nil
        }
        guard let startIndex = text.index(text.startIndex, offsetBy: start, limitedBy: text.endIndex),
              let endIndex = text.index(text.startIndex, offsetBy: end, limitedBy: text.endIndex) else {
            return nil
        }
        return NSRange(startIndex..<endIndex, in: text)
    }
}
