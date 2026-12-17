//
//  GroupChatDBCoordinator+Member.swift
//  MOSS
//

import MossClientDB
import MossClientRelay
import MossNostrKit

extension GroupChatDBCoordinator {

    /// Member changes: handle the update response body, involving role changes
    func handleMemberUpdated(
        groupId: String,
        versionNumber: GroupVersionNumber,
        addedMemberList: [GroupChatResponseMemberItem] = [],
        removedMemberList: [GroupChatResponseMemberItem] = []
    ) throws {
        try UserDatabaseHelper.run { [weak self] _ in
            guard let self else { return }
            let currentMemberVer = groupMemberOpr.findVer(id: groupId)
            if versionNumber.memberVer < currentMemberVer {
                // Version not updated, ignore
                Self.logInfo("Ignore member update for group \(groupId), current memberVer: \(currentMemberVer), incoming memberVer: \(versionNumber.memberVer)")
                return
            }

            // Delete members who left
            let removedPubkeyList = removedMemberList.map { $0.pubkey }
            try groupMemberOpr.delete(id: groupId, pubkeyList: removedPubkeyList)

            if addedMemberList.count > 0 {
                let dtos = addedMemberList.map { item in
                    GroupMemberDTO(
                        groupId: groupId,
                        pubkey: item.pubkey,
                        alias: item.alias,
                        orderIndex: item.sortId,
                        memberVer: versionNumber.memberVer
                    )
                }
                try dtos.forEach { dto in
                    try self.groupMemberOpr.upsert(dto)
                }
            }

            // Update the version of all members of this group to the latest
            try groupMemberOpr.updateAllMemberVer(groupId: groupId, memberVer: versionNumber.memberVer)

            /* Update alias in the extension database */
            // [[pubkey, alias]]
            let aliasArray = addedMemberList.compactMap { item -> [String]? in
                if let alias = item.alias {
                    return [item.pubkey, alias]
                } else {
                    return nil
                }
            }
            // Update alias in the extension database
            // XXX: In theory, every place that calls groupMemberOpr insert/upsert needs to update alias info as well
            extensionService.upsert(groupId: groupId, aliasData: aliasArray)
        }

        // XXX: The call site could possibly be optimized
        RelayClient.reSubscribeEvent()
    }

    /// Apply the member change log; returns whether I joined the group in this change
    func applyMemberChangeLogs(
        groupId: String,
        memberChangeLogs: [GroupChatMemberListInfo],
        isClearOldMembers: Bool
    ) throws -> Bool {
        guard let memberVer = memberChangeLogs.first?.memberVer else {
            return false
        }
        // List of member pubkeys to remove from the database
        var removedPubkeyList: [String] = []
        // List of member entities to add or update
        var addedMemberEntities: [GroupMemberEntity] = []
        // Mark whether I joined the group in this change
        var selfJoined = false
        memberChangeLogs.forEach { item in
            switch item.action {
            case .join, .aliasRename, .change:
                let entity = transferMemberEntity(groupId: groupId, item)
                addedMemberEntities.append(entity)

                if item.action == .join, item.pubkey == userKeyPair.publicKeyHex {
                    selfJoined = true
                }
            case .left:
                removedPubkeyList.append(item.pubkey)
            }
        }

        /* Update alias in the extension database */
        // [[pubkey, alias]]
        let aliasArray = addedMemberEntities.compactMap { item -> [String]? in
            if let alias = item.alias {
                return [item.pubkey, alias]
            } else {
                return nil
            }
        }

        try UserDatabaseHelper.run { [weak self] _ in
            guard let self else { return }
            // If the removal list contains me, I left or was kicked out of the group
            // All member data of this group must be deleted; nothing else needs handling afterwards
            if removedPubkeyList.contains(userKeyPair.publicKeyHex) {
                try groupMemberOpr.deleteAll(id: groupId)
                return
            }

            if isClearOldMembers {
                /* Full replacement of the member list requires deleting the old member data */
                try groupMemberOpr.deleteAll(id: groupId)
            }
            // Perform the database operations
            try groupMemberOpr.delete(id: groupId, pubkeyList: removedPubkeyList)
            try groupMemberOpr.insert(with: addedMemberEntities)
            // Update the version of all members of this group to the latest
            try groupMemberOpr.updateAllMemberVer(groupId: groupId, memberVer: memberVer)
            // Update alias in the extension database
            // XXX: In theory, every place that calls groupMemberOpr insert/upsert needs to update alias info as well
            extensionService.upsert(groupId: groupId, aliasData: aliasArray)
        }

        // XXX: The call site could possibly be optimized
        RelayClient.reSubscribeEvent()
        return selfJoined
    }

    private func transferMemberEntity(groupId: String, _ data: GroupChatMemberListInfo) -> GroupMemberEntity {
        let role: GroupMemberRole = GroupMemberRole.from(string: data.role)
        let entity = GroupMemberEntity(id: groupId, pubkey: data.pubkey, alias: data.alias, role: role, orderIndex: data.sortId, memberVer: data.memberVer)
        return entity
    }
}
