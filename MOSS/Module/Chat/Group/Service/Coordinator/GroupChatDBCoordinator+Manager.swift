//
//  GroupChatDBCoordinator+Manager.swift
//  MOSS
//

import MossClientDB
import MossClientRelay

extension GroupChatDBCoordinator {

    /// Handling when an API response or a subscription delivers new genkey data
    @discardableResult
    func handleGenkeyUpdated(
        groupId: String,
        versionNumber: GroupVersionNumber,
        encryptedGenkey: GroupChatEncryptedGenkey
    ) throws -> GroupKeyEntity {
        let keyEntity = try GroupHelper.generateKeyEntity(
            groupId: groupId,
            keyPair: userKeyPair,
            encryptedKey: encryptedGenkey.encryptedKey,
            encryptPubkey: encryptedGenkey.encryptPubkey,
            genkeyVer: versionNumber.genkeyVer
        )
        try GroupKeyOpr.shared.insert(keyEntity)

        return keyEntity
    }

    /// Handle the group dissolve response
    func handleDisbandGroup(_ data: GroupChatDisbandResponse) throws {
        let groupId = data.groupId
        let oldVer = groupMetadataOpr.findVer(id: groupId)
        let newVer = data.versionNumber.metadataVer
        if newVer < oldVer {
            Self.logInfo("Ignore disband group \(groupId) ver update \(oldVer) -> \(newVer)")
            return
        }
        try UserDatabaseHelper.run(transaction: { _ in
            // Update the group metadata ver
            try GroupMetadataOpr.shared.updateVer(id: groupId, ver: newVer)
            // Mark the group as dissolved in the database
            try GroupMetadataOpr.shared.updateDisbanded(groupId: groupId)
            // Remove all group members
            try GroupMemberOpr.shared.deleteAll(id: groupId)
        })

        // Update subscriptions; dissolved groups are no longer subscribed
        RelayClient.reSubscribeEvent()
    }
}
