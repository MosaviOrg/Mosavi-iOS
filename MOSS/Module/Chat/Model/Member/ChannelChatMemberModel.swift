//
//  ChannelChatMemberModel.swift
//  MOSS
//

import MossClientNet
import MossClientDB
import Foundation
import MossNostrKit
import MossKit

/// Member display model within a channel, used for member lists, member selection, Mention, channel owner transfer, etc.
/// - Prefers the nickname and avatar returned by the API
/// - Supports anonymous member display
/// - Avoids triggering batch metadata fetches when rendering the member list
class ChannelChatMemberModel: ChatMemberModel {
    private let remoteName: String?
    private let remoteAvatar: String?
    private let channelAlias: String?
    let role: ChannelMemberRole
    let isAnonymous: Bool

    init(
        pubkey: String,
        channelId: String?,
        role: ChannelMemberRole = .member,
        isAnonymous: Bool = false,
        remoteName: String? = nil,
        remoteAvatar: String? = nil,
        channelAlias: String? = nil
    ) {
        self.role = role
        self.isAnonymous = isAnonymous
        self.remoteName = remoteName
        self.remoteAvatar = remoteAvatar
        self.channelAlias = channelAlias
        super.init(pubkey: pubkey, chatId: channelId, chatType: .channel)
    }

    var channelAliasText: String? {
        let alias = channelAlias?.trimmed ?? memberAliasName?.trimmed
        guard let alias, !alias.isEmpty else {
            return nil
        }
        return String(format: "universal_label_value_format".localized, "universal_channel_alias".localized, alias)
    }

    override var userName: String {
        if let remoteName, remoteName.count > 0 {
            return remoteName
        }
        return NostrUtils.shortenPubkey(pubkey)
    }

    override func resolveAvatarURL(userEntity: UserMetadataEntity?) -> URL? {
        if let remoteAvatar, let url = URL(string: remoteAvatar) {
            return url
        }
        return nil
    }

    override func resolveMemberAliasName() -> String? {
        guard let channelId = _chatId else {
            return nil
        }
        let memberEntity = ChannelMemberOpr.shared.find(channelId: channelId, pubkey: pubkey)
        return memberEntity?.alias
    }

    override func enqueueMetadataFetch(userEntity: UserMetadataEntity?) {
        _ = userEntity
    }
}
