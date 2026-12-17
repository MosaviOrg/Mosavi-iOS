//
//  GroupChatMemberModel.swift
//  MOSS
//

/// Member display model within a group, used for member lists, member selection, Mention, group owner transfer, join requests, etc.
/// - Supports in-group nicknames
/// - Supports group role badges
import MossClientDB

class GroupChatMemberModel: ChatMemberModel {
    var role: GroupMemberRole?

    init(
        pubkey: String,
        groupId: String?,
        role: GroupMemberRole? = nil
    ) {
        self.role = role
        super.init(pubkey: pubkey, chatId: groupId, chatType: .group)
    }

    override func resolveMemberAliasName() -> String? {
        guard let groupId = _chatId else {
            return nil
        }
        let memberEntity = GroupMemberOpr.shared.find(groupId: groupId, pubkey: pubkey)
        return memberEntity?.alias
    }
}
