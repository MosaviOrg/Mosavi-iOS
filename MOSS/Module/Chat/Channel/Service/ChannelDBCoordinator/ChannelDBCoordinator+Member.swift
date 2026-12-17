//
//  ChannelDBCoordinator+Member.swift
//  MOSS
//

import MossClientDB
import MossClientRelay
import Foundation
import MossNostrKit

extension ChannelDBCoordinator {
    // MARK: - Member Mutation

    func updateMemberAlias(channelId: String, pubkey: String, alias: String) throws {
        let dto = ChannelMemberDTO(
            channelId: channelId,
            pubkey: pubkey,
            alias: alias
        )
        try channelMemberOpr.upsert(dto, isNotify: true)
    }

    /// Local convergence after the current user leaves invisible mode.
    func updateMemberHidden(
        channelId: String,
        pubkey: String,
        alias: String?,
        isHidden: Bool
    ) throws {
        let dto = ChannelMemberDTO(
            channelId: channelId,
            pubkey: pubkey,
            alias: alias,
            isHidden: isHidden
        )
        try channelMemberOpr.upsert(dto, isNotify: true)
    }

    /// Local convergence after the current user leaves / is removed from the channel
    func applyChannelSessionRemoved(channelId: String, pubkey: String) throws {
        try channelMemberOpr.delete(
            id: channelId,
            pubkey: pubkey,
            isNotify: true
        )
        try channelMetadataOpr.updateMemberCount(
            id: channelId,
            memberCount: 0,
            isNotify: true
        )
    }

    /// Local member table convergence after blacklisting succeeds.
    /// A blacklisted user is no longer a channel member; if their local role is admin, it is cleaned up along with the member record.
    func applyBlacklistedMembers(channelId: String, pubkeys: [String]) throws {
        guard !pubkeys.isEmpty else {
            return
        }
        try channelMemberOpr.delete(
            id: channelId,
            pubkeyList: pubkeys,
            isNotify: true
        )
    }

    /// Local convergence after the current user is blacklisted by the channel.
    func handleChannelBlocked(channelId: String) throws {
        let deletedMsgAt = Int64(Date().currentTimestamp)
        try ChatOpr.shared.update(
            id: channelId,
            deletedMsgAt: deletedMsgAt,
            chatting: false,
            isNotify: true
        )
        try channelMemberOpr.deleteAll(id: channelId, isNotify: true)
        try MessageFTSOpr.shared.delete(chatId: channelId, deletedMsgAt: deletedMsgAt)
        NotificationCenter.default.post(name: .chatDidClearHistory, object: channelId)

        let chatExtAttrSender = SendChatExtAttr(keyPair: userKeyPair)
        chatExtAttrSender.sendEvent(
            recipient: channelId,
            deletedMsgAt: deletedMsgAt,
            chatting: false
        )
        ChannelService.popToRootIfChannelMessagePageExists(channelId: channelId)
    }

    /// Local convergence after adding admins succeeds (based on the API's succeeded)
    func applyAddedAdmins(channelId: String, succeededPubkeys: [String]) throws {
        guard !succeededPubkeys.isEmpty else {
            return
        }

        var existingPubkeys: [String] = []
        var newAdminEntities: [ChannelMemberEntity] = []

        for pubkey in succeededPubkeys {
            if channelMemberOpr.exist(id: channelId, pubkey: pubkey) {
                existingPubkeys.append(pubkey)
            } else {
                newAdminEntities.append(
                    ChannelMemberEntity(
                        id: channelId,
                        pubkey: pubkey,
                        role: .admin,
                        alias: nil,
                        isHidden: false
                    )
                )
            }
        }

        if !newAdminEntities.isEmpty {
            try channelMemberOpr.insert(with: newAdminEntities, isNotify: true)
        }
        if !existingPubkeys.isEmpty {
            try channelMemberOpr.addAdmin(
                channelId: channelId,
                pubkeyList: existingPubkeys,
                isNotify: true
            )
        }
    }

    /// Local convergence after removing admins succeeds (based on the API's succeeded)
    func applyRemovedAdmins(channelId: String, succeededPubkeys: [String]) throws {
        guard !succeededPubkeys.isEmpty else {
            return
        }
        try channelMemberOpr.removeAdmin(
            channelId: channelId,
            pubkeyList: succeededPubkeys,
            isNotify: true
        )
    }

    /// Batch write/update the member list (grouped by channel)
    func upsertMemberList(_ memberList: [ChannelApiMember]) throws {
        // The memberList returned by the server is a member delta/summary; for non-joined states the corresponding channel member cache must be cleared.
        var joinedMembers: [ChannelApiMember] = []
        for member in memberList {
            switch member.normalizedState {
            case .joined:
                try handleAnonymousJoinedMember(member)
                joinedMembers.append(member)
            case .left:
                try handleLeftMember(member)
            case .removed:
                try handleRemovedMember(member)
            case .blocked:
                try handleBlockedMember(member)
            }
        }

        try upsertJoinedMemberList(joinedMembers)
    }

    /// Write the latest owner + all admins snapshot carried by the metadata push, and correct the local role cache.
    /// Note: the snapshot does not contain all regular members, so only the stale owner/admin cache is cleared, and regular members are not deleted by the snapshot.
    func upsertOwnerAdminSnapshot(
        channelId: String,
        memberList: [ChannelApiMember]
    ) throws {
        guard !memberList.isEmpty else {
            return
        }

        let memberEntities = normalizeMemberEntities(memberList: memberList)
        try channelMemberOpr.replaceOwnerAdminSnapshot(
            channelId: channelId,
            entities: memberEntities,
            isNotify: true
        )
    }

    // MARK: - Member Normalization

    /// Normalize the memberList returned by the server:
    /// 1. Map owner/admin/member to the local member table
    /// 2. Only write joined/null members; for invalid members the caller clears the channel member cache by state
    /// 3. Follow the server's data entirely with no local completion (avoids misjudging the anonymous state)
    func normalizeMemberEntities(
        memberList: [ChannelApiMember]
    ) -> [ChannelMemberEntity] {
        return memberList.compactMap { item in
            guard item.normalizedState == .joined else {
                return nil
            }
            return makeMemberEntity(from: item)
        }
    }

    // MARK: - Private

    private func handleLeftMember(_ member: ChannelApiMember) throws {
        if member.pubkey == userKeyPair.publicKeyHex {
            try channelMemberOpr.deleteAll(id: member.channelId, isNotify: true)
            try appendMemberLeftNotification(channelId: member.channelId, updatedAt: member.updatedAt)
        }
    }

    private func handleAnonymousJoinedMember(_ member: ChannelApiMember) throws {
        guard member.pubkey == userKeyPair.publicKeyHex,
              member.isHidden,
              channelMemberOpr.find(channelId: member.channelId, pubkey: member.pubkey) == nil else {
            return
        }

        // When the local side first receives my own anonymous member entry, fill in the in-channel tip message.
        try appendAnonymousJoinNotification(channelId: member.channelId, updatedAt: member.updatedAt)
    }

    private func handleRemovedMember(_ member: ChannelApiMember) throws {
        if member.pubkey == userKeyPair.publicKeyHex {
            try channelMemberOpr.deleteAll(id: member.channelId, isNotify: true)
            try appendMemberRemovedSelfNotification(channelId: member.channelId, updatedAt: member.updatedAt)
        }
    }

    private func handleBlockedMember(_ member: ChannelApiMember) throws {
        if member.pubkey == userKeyPair.publicKeyHex {
            try handleChannelBlocked(channelId: member.channelId)
        }
    }

    private func upsertJoinedMemberList(_ memberList: [ChannelApiMember]) throws {
        let membersByChannelId = Dictionary(grouping: memberList, by: { $0.channelId })
        for (_, members) in membersByChannelId {
            let memberEntities = normalizeMemberEntities(memberList: members)
            if !memberEntities.isEmpty {
                try channelMemberOpr.insert(with: memberEntities, isNotify: true)
            }
        }
    }

    private func makeMemberEntity(from item: ChannelApiMember) -> ChannelMemberEntity {
        return ChannelMemberEntity(
            id: item.channelId,
            pubkey: item.pubkey,
            role: localMemberRole(from: item.role),
            alias: item.alias,
            isHidden: item.isHidden
        )
    }

    private func localMemberRole(from role: ChannelApiMemberRole) -> ChannelMemberRole {
        switch role {
        case .owner:
            return .owner
        case .admin:
            return .admin
        case .member:
            return .member
        }
    }
}
