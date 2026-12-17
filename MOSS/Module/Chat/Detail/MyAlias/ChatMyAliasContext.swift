//
//  ChatMyAliasContext.swift
//  MOSS
//

import MossClientDB
import Foundation
import MossKit

struct ChatMyAliasTexts {
    let title: String
    let desc: String
}

enum ChatMyAliasContext {
    case group(groupId: String)
    case channel(channelId: String)

    var chatId: String {
        switch self {
        case .group(let groupId):
            return groupId
        case .channel(let channelId):
            return channelId
        }
    }

    var texts: ChatMyAliasTexts {
        switch self {
        case .group:
            return ChatMyAliasTexts(
                title: "group_alias_in_group_title".localized,
                desc: "group_alias_in_group_desc".localized
            )
        case .channel:
            return ChatMyAliasTexts(
                title: "channel_profile_my_nickname_entry_label".localized,
                desc: "channel_profile_my_nickname_visibility_tip".localized
            )
        }
    }

    var currentAlias: String? {
        switch self {
        case .group(let groupId):
            return GroupMemberOpr.shared.findSelf(groupId: groupId)?.alias
        case .channel(let channelId):
            return ChannelMemberOpr.shared.findSelf(channelId: channelId)?.alias
        }
    }
}
