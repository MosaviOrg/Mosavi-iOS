//
//  ChannelMemberListModel.swift
//  MOSS
//

import MossClientDB

struct ChannelMemberListSection {
    let title: String
    let members: [ChannelMemberListModel]
}

/// Unified display item for the channel member list page.
///
/// Hides field differences between data sources (member list API, blacklist API, etc.),
/// so the page layer handles display, grouping, selection, and conversion to the Cell display model uniformly.
struct ChannelMemberListModel {
    let channelId: String
    let pubkey: String
    let role: ChannelMemberRole
    let alias: String?
    let isAnonymous: Bool
    let name: String?
    let avatar: String?

    init(
        channelId: String,
        pubkey: String,
        role: ChannelMemberRole,
        alias: String?,
        isAnonymous: Bool = false,
        name: String? = nil,
        avatar: String? = nil
    ) {
        self.channelId = channelId
        self.pubkey = pubkey
        self.role = role
        self.alias = alias
        self.isAnonymous = isAnonymous
        self.name = name
        self.avatar = avatar
    }

    init(apiMember: ChannelApiMember) {
        self.init(
            channelId: apiMember.channelId,
            pubkey: apiMember.pubkey,
            role: ChannelMemberRole.from(string: apiMember.role.rawValue),
            alias: apiMember.alias,
            isAnonymous: apiMember.isHidden,
            name: apiMember.name,
            avatar: apiMember.avatar
        )
    }

    init(blacklistUser: ChannelBlacklistUser, channelId: String) {
        self.init(
            channelId: channelId,
            pubkey: blacklistUser.pubkey,
            role: .member,
            alias: nil,
            name: blacklistUser.name,
            avatar: blacklistUser.avatar
        )
    }

    /// Reuse the existing generic member display model to minimize Cell layer changes
    func makeChatMemberModel() -> ChatMemberModel {
        return ChannelChatMemberModel(
            pubkey: pubkey,
            channelId: channelId,
            role: role,
            isAnonymous: isAnonymous,
            remoteName: name,
            remoteAvatar: avatar,
            channelAlias: alias
        )
    }
}
