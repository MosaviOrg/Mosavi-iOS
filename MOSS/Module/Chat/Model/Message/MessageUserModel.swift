//
//  MessageUserModel.swift
//  MOSS
//

import MossClientNet
import MossClientDB
import UIKit
import MossNostrKit

class MessageUserModel: NSObject {
    var pubkey: String
    /// User original display name
    var name: String?

    /// User alias name by self
    var userAlias: String?

    /// Member's nickname within the current conversation (group/channel); takes priority over the profile nickname.
    var memberAlias: String?
    /// Group member role; only set for group chat messages.
    var groupMemberRole: GroupMemberRole?
    /// Channel member role; only set for channel messages.
    var channelMemberRole: ChannelMemberRole?
    var avatarURL: URL?

    var userName: String {
        if let userAlias, userAlias.count > 0 {
            return userAlias
        } else if let memberAlias, memberAlias.count > 0 {
            return memberAlias
        } else if let name, name.count > 0 {
            return name
        } else {
            return NostrUtils.shortenPubkey(pubkey)
        }
    }

    init(pubkey: String, name: String? = nil, avatarURL: URL? = nil) {
        self.pubkey = pubkey
        self.name = name
        self.avatarURL = avatarURL
    }

    func updateModel(chatID: String, chatType: ChatType) {
        memberAlias = nil
        groupMemberRole = nil
        channelMemberRole = nil

        switch chatType {
        case .dm:
            break
        case .channel:
            let memberEntity = ChannelMemberOpr.shared.find(channelId: chatID, pubkey: pubkey)
            if let alias = memberEntity?.alias, alias.count > 0 {
                memberAlias = alias
            }
            channelMemberRole = memberEntity?.role
        case .group:
            let memberEntity = GroupMemberOpr.shared.find(groupId: chatID, pubkey: pubkey)
            if let alias = memberEntity?.alias, alias.count > 0 {
                memberAlias = alias
            }
            groupMemberRole = memberEntity?.role
        case .team:
            let lng = SettingsServiceInstance.appLanguage
            let teamEntity = ServerMetadataOpr.shared.find(id: chatID, lang: lng)
            name = teamEntity?.name
            avatarURL = teamEntity?.avatarURL
        }
    }

    override var debugDescription: String {
        return "MessageUserModel(pubkey: \(pubkey), name: \(name ?? ""), userAlias: \(userAlias ?? ""), memberAlias: \(memberAlias ?? ""))"
    }
}
