//
//  GroupService+DataHandle.swift
//  MOSS
//

/// Handle complex data returned by group APIs or wss
import MossClientDB
import MossClientRelay

extension GroupService {
    /// Handle group creation data
    @discardableResult
    func handleCreateGroup(_ data: GroupChatCreateResponse) throws -> GroupMetadataEntity {
        let groupId = data.groupId
        let owner = data.owner

        /* key */
        // Store the keyEntity in the database first, so later functions can query it directly by gen pubkey
        let keyEntity: GroupKeyEntity = try dbCoordinator.handleGenkeyUpdated(
            groupId: groupId,
            versionNumber: data.versionNumber,
            encryptedGenkey: data.genkey
        )

        /* metadata */
        let metadataEntity = try dbCoordinator.handleMetadataUpdated(
            groupId: groupId,
            versionNumber: data.versionNumber,
            owner: owner,
            metadata: data.metadata
        )

        /* members */
        let memberEntities = Self.generateMemberEntities(
            groupId: groupId,
            owner: owner,
            adminList: data.adminList,
            members: data.memberList,
            versionNumber: data.versionNumber
        )
        try groupMemberOpr.insert(with: memberEntities)

        Task {
            // Newly joined the group, pull history messages
            try? await GroupHelper.getGroupMsgs(genPubkey: keyEntity.pubkey)
        }

        // Subscribe to messages
        RelayClient.reSubscribeEvent()
        // Time of joining the group
        joinGroupCheckPoint(groupId: groupId)

        return metadataEntity
    }

    /// Only update genkey and metadata admin, and also update the subscription
    func handleGenkeyMetadataUpdated(
        groupId: String,
        versionNumber: GroupVersionNumber,
        encryptedGenkey: GroupChatEncryptedGenkey,
        owner: String? = nil,
        metadata: GroupChatMetadata? = nil,
        adminList: [String]? = nil
    ) throws {
        // Store the keyEntity in the database first, so later functions can query it directly by gen pubkey
        try dbCoordinator.handleGenkeyUpdated(
            groupId: groupId,
            versionNumber: versionNumber,
            encryptedGenkey: encryptedGenkey
        )

        if let metadata {
            try dbCoordinator.handleMetadataUpdated(
                groupId: groupId,
                versionNumber: versionNumber,
                owner: owner,
                metadata: metadata
            )
        }

        /* Admins */
        try dbCoordinator.handleRolesReset(
            groupId: groupId,
            versionNumber: versionNumber,
            owner: owner,
            adminList: adminList
        )

        /* Re-subscribe to the group */
        RelayClient.reSubscribeEvent()
    }

    /// Unified handling of Member related responses
    func handleMemberCommonData(_ data: GroupChatMemberCommonResponseData) async throws {
        let versionNumber = data.versionNumber
        let groupId = data.groupId

        /* key */
        var keyEntity: GroupKeyEntity?
        if let genkey = data.genkey {
            // Store the keyEntity in the database first, so later functions can query it directly by gen pubkey
            keyEntity = try dbCoordinator.handleGenkeyUpdated(
                groupId: groupId,
                versionNumber: versionNumber,
                encryptedGenkey: genkey
            )
        }
        /* metadata */
        if let metadata = data.metadata {
            try dbCoordinator.handleMetadataUpdated(
                groupId: groupId,
                versionNumber: versionNumber,
                owner: data.owner,
                metadata: metadata
            )
        }

        /* Incrementally fetch the member list */
        try await updateGroupMemberList(for: groupId, versionNumber: versionNumber)

        /* Admins */
        try dbCoordinator.handleRolesReset(
            groupId: groupId,
            versionNumber: versionNumber,
            owner: data.owner,
            adminList: data.adminList
        )

        // When the genkey was updated
        if let keyEntity {
            // Re-pull history messages
            try? await GroupHelper.getGroupMsgs(genPubkey: keyEntity.pubkey)
            // Re-subscribe to the group
            RelayClient.reSubscribeEvent()
        }
    }

    /// Update the group member list via API
    /// and update the genkey as well
    func updateGroupMemberList(
        for groupId: String,
        versionNumber: GroupVersionNumber
    ) async throws {
        let memberVer = groupMemberOpr.findVer(id: groupId)
        let newMemberVer = versionNumber.memberVer
        if newMemberVer < memberVer {
            // Only refresh the member list when the version returned by wss is greater than the local one
            ChatILog("Ignore update member list for group \(groupId), current memberVer: \(memberVer), new memberVer: \(newMemberVer)")
            return
        }
        ChatDLog("Updating member list for group \(groupId), current memberVer: \(memberVer), new memberVer: \(newMemberVer)")
        let groupInfo = GroupChatPaginatedRequestParams.GroupInfo(
            groupId: groupId,
            versionNumber: .init(
                memberVer: memberVer,
                genkeyVer: 0,
                metadataVer: 0
            )
        )
        let memberTask = GroupHelperMemberListTask(userKeyPair: keypair, groupList: [groupInfo])
        try await memberTask.execute()
        ChatDLog("Updated member list finished for group \(groupId), new memberVer: \(newMemberVer)")
        // If any groups need a genkey update, perform it
        let updateGenkeyTask = GroupHelperUpdateGenkeyTask(userKeyPair: keypair)
        await updateGenkeyTask.execute()
        ChatDLog("Updated member list genkey finished for group \(groupId)")

        // Update subscriptions
        RelayClient.reSubscribeEvent()
    }

    /// Generate member entities from the member list and admin list, marking member roles
    /// - Parameters:
    ///   - groupId: group ID
    ///   - owner: owner public key (optional); if omitted, all members are regular members, and the members list does not contain the owner
    ///   - members: member list
    ///   - adminList: admin public key list (optional); if omitted, all non-owner members are regular members, and the members list does not contain admins
    ///   - versionNumber: version number
    /// - Returns: list of member entities
    static func generateMemberEntities(
        groupId: String,
        owner: String? = nil,
        adminList: [String] = [],
        members: [GroupChatResponseMemberItem],
        versionNumber: GroupVersionNumber
    ) -> [GroupMemberEntity] {
        var entities: [GroupMemberEntity] = []

        for member in members {
            let role: GroupMemberRole
            if member.pubkey == owner {
                role = .owner
            } else if adminList.contains(member.pubkey) {
                role = .admin
            } else {
                role = .member
            }

            let entity = GroupMemberEntity(
                id: groupId,
                pubkey: member.pubkey,
                role: role,
                orderIndex: member.sortId,
                memberVer: versionNumber.memberVer
            )
            entities.append(entity)
        }

        return entities
    }

    // MARK: - sync data handling

    internal func handleSyncGenkey(groupId: String, genkeyList: [GroupChatGenkeyInfo]?) throws {
        guard let genkeyList, !genkeyList.isEmpty else {
            return
        }

        let entities = genkeyList.compactMap { item in
            try? GroupHelper.generateKeyEntity(
                groupId: groupId,
                keyPair: keypair,
                encryptedKey: item.encryptedKey,
                encryptPubkey: item.encryptPubkey,
                genkeyVer: item.genkeyVer
            )
        }
        try GroupKeyOpr.shared.insert(entities)
    }

    internal func handleSyncMetadata(
        groupId: String,
        versionNumber: GroupVersionNumber,
        owner: String? = nil,
        metadata: GroupChatMetadata? = nil,
        adminList: [String]? = nil
    ) throws {
        if let metadata {
            try dbCoordinator.handleMetadataUpdated(
                groupId: groupId,
                versionNumber: versionNumber,
                metadata: metadata
            )
        }

        /* Admins */
        try dbCoordinator.handleRolesReset(
            groupId: groupId,
            versionNumber: versionNumber,
            owner: owner,
            adminList: adminList
        )
    }

    internal func handleSyncMembers(groupId: String, memberList: [GroupChatMemberListInfo]?, isClearOldMembers: Bool) throws {
        guard let memberList, !memberList.isEmpty else {
            return
        }
        let didJoinGroup = try dbCoordinator.applyMemberChangeLogs(
            groupId: groupId,
            memberChangeLogs: memberList,
            isClearOldMembers: isClearOldMembers
        )
        // After the DB write completes, GroupService triggers the join checkpoint.
        if didJoinGroup {
            joinGroupCheckPoint(groupId: groupId)
        }
    }
}
