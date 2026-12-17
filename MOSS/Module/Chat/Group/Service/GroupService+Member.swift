//
//  GroupService+Member.swift
//  MOSS
//

import MossNostrKit

extension GroupService {

    // MARK: - Public Methods

    /// Update my own group nickname
    func updateMemberAlias(groupId: String, alias: String) async throws {
        let groupVersionNumber = GroupHelper.groupVersionNumber(for: groupId)
        let params = GroupChatUpdateMemberAliasRequestParams(versionNumber: groupVersionNumber, alias: alias)
        let response = try await groupMemberUpdateAliasApi(groupId: groupId, params: params)
        // Update the member alias DB
        if let memberList = response.memberList {
            try dbCoordinator.handleMemberUpdated(groupId: groupId, versionNumber: groupVersionNumber, addedMemberList: memberList)
        }
        // Fully update member data
        try await handleMemberCommonData(response)
    }

    /// Owner/admin adds group members
    /// - Parameters:
    ///  - id: group id
    ///  - members: members to add
    func addMemberV2(id: String, members selectedMembers: [String]) async throws {
        if selectedMembers.isEmpty {
            return
        }

        // Prepare data
        let (genkey, membersGenkey, metadata, groupVersionNumber, eventList, nostrEvents) = try await prepareAddMemberData(
            groupId: id,
            newMembers: selectedMembers
        )

        /* API request */
        let params = GroupChatUpdateMemberRequestParams(
            versionNumber: groupVersionNumber,
            genPubkey: genkey.publicKeyHex,
            memberGenkeyList: membersGenkey,
            metadata: metadata,
            eventList: eventList
        )
        let response = try await addGroupMembersApi(groupId: id, params: params)

        /* handle response */
        if let genkey = response.genkey {
            try handleGenkeyMetadataUpdated(
                groupId: id,
                versionNumber: response.versionNumber,
                encryptedGenkey: genkey,
                owner: response.owner,
                metadata: response.metadata,
                adminList: response.adminList
            )
        }
        if let memberList = response.memberList {
            try dbCoordinator.handleMemberUpdated(
                groupId: id,
                versionNumber: response.versionNumber,
                addedMemberList: memberList
            )
        }

        publishEvents(nostrEvents)
    }

    /// Remove group members
    /// - Parameters:
    ///  - id: group id
    ///  - members: members to remove
    func removeMemberV2(
        id: String,
        members selectedMembers: [String]
    ) async throws {
        if selectedMembers.isEmpty {
            return
        }
        let groupVersionNumber = GroupHelper.groupVersionNumber(for: id)

        /* genkey */
        // Create the genkey
        let genkey = GroupTool.createGroupKey()

        /* member */
        // Old member list
        let oldMembers = groupMemberOpr.find(id: id)

        // New full member list
        var allMemberSet = Set<String>()
        oldMembers.forEach { allMemberSet.insert($0.pubkey) }
        selectedMembers.forEach({ allMemberSet.remove($0) })
        let allMembers = Array(allMemberSet)

        let membersGenkeyWithoutAction = try generateMemberEncryptedGenkey(
            encryptKey: keypair,
            genkey: genkey,
            members: allMembers
        )

        // Add the action field to the selected members
        let removedMemberListWithAction: [GroupChatMemberEncryptedGenkey] = selectedMembers.map { pubkey in
            return GroupChatMemberEncryptedGenkey(
                pubkey: pubkey,
                encryptedKey: "",  // encryptedKey may be empty when removing members
                action: .remove
            )
        }
        let membersGenkey = membersGenkeyWithoutAction + removedMemberListWithAction

        /* metadata */
        let metadata = try encryptCurrentMetadata(for: id, with: genkey)

        /* event list */
        // The removal message should be sent with the genkey from before the update
        let preGenkey = try GroupHelper.getNewestGenkey(id)
        var eventList: [String] = []
        var nostrEvents: [NostrEvent] = []
        /* Removal notification message kind=1059 #k=3042 msg_type=10 */
        let memberRemovedMsgEvent = try createMemberRemovedMsgEvent(
            groupId: id,
            genkey: preGenkey,
            removedMembers: selectedMembers
        )
        nostrEvents.append(memberRemovedMsgEvent)
        if let eventString = memberRemovedMsgEvent.toJsonString() {
            eventList.append(eventString)
        }

        /* API request */
        let params = GroupChatUpdateMemberRequestParams(
            versionNumber: groupVersionNumber,
            genPubkey: genkey.publicKeyHex,
            memberGenkeyList: membersGenkey,
            metadata: metadata,
            eventList: eventList
        )
        let response = try await removeGroupMembersApi(groupId: id, params: params)

        /* handle response */
        if let genkey = response.genkey {
            try handleGenkeyMetadataUpdated(
                groupId: id,
                versionNumber: response.versionNumber,
                encryptedGenkey: genkey,
                owner: response.owner,
                metadata: response.metadata,
                adminList: response.adminList
            )
        }
        if let memberList = response.memberList {
            try dbCoordinator.handleMemberUpdated(
                groupId: id,
                versionNumber: response.versionNumber,
                removedMemberList: memberList
            )
        }
        publishEvents(nostrEvents)
    }

    /// A group member invites new members to the group
    /// - Parameters:
    ///  - id: group id
    ///  - members: invited members
    func inviteMemberV2(
        id: String,
        members selectedMembers: [String]
    ) async throws {
        if selectedMembers.isEmpty {
            return
        }
        let userKeyPair = keypair
        let groupVersionNumber = GroupHelper.groupVersionNumber(for: id)

        /* genkey */
        // Query the latest genkey
        let genkey = try GroupHelper.getNewestGenkey(id)

        /* member */
        let membersGenkey = try generateMemberEncryptedGenkey(
            encryptKey: userKeyPair,
            genkey: genkey,
            members: selectedMembers
        )

        /* event list */
        var eventList: [String] = []
        var nostrEvents: [NostrEvent] = []
        /* Invitation notification message kind=1059 #k=3042 msg_type=10 */
        let memberInvitedMsgEvent = try createMemberAddedMsgEvent(
            groupId: id,
            genkey: genkey,
            addedMembers: selectedMembers
        )
        nostrEvents.append(memberInvitedMsgEvent)
        if let eventString = memberInvitedMsgEvent.toJsonString() {
            eventList.append(eventString)
        }

        /* API request */
        let params = GroupChatInviteMemberRequestParams(
            versionNumber: groupVersionNumber,
            genPubkey: genkey.publicKeyHex,
            inviteeGenkeyList: membersGenkey,
            eventList: eventList
        )
        let response = try await inviteGroupMembersApi(groupId: id, params: params)

        if let memberList = response.memberList {
            try dbCoordinator.handleMemberUpdated(
                groupId: id,
                versionNumber: response.versionNumber,
                addedMemberList: memberList
            )
        }
        publishEvents(nostrEvents)
    }

    /// Leave a group; if the user is an admin, the genkey must also be updated
    func leaveGroupV2(id: String) async throws {
        guard let userEntity = groupMemberOpr.findSelf(groupId: id) else {
            throw GroupServiceError.memberNotFound
        }
        // Determine whether the user is an admin
        let isAdmin = userEntity.role == .admin

        let versionNumber = GroupHelper.groupVersionNumber(for: id)

        var params: GroupChatLeaveGroupRequestParams

        if !isAdmin {
            /* If not an admin, the genkey does not need updating */
            params = GroupChatLeaveGroupRequestParams(
                versionNumber: versionNumber,
                eventList: []
            )
        } else {
            /* If an admin, the genkey must be updated */

            /* genkey */
            // Create the genkey
            let genkey = GroupTool.createGroupKey()

            /* member */
            // Get the current group member list
            let currentMemberEntities = groupMemberOpr.find(id: id)
            // Filter out myself
            let membersWithoutMe = currentMemberEntities.map { $0.pubkey }.filter { $0 != keypair.publicKeyHex }
            let membersGenkey = try generateMemberEncryptedGenkey(
                encryptKey: keypair,
                genkey: genkey,
                members: membersWithoutMe
            )

            /* metadata */
            let metadata = try encryptCurrentMetadata(for: id, with: genkey)

            /* API request */
            params = GroupChatLeaveGroupRequestParams(
                versionNumber: versionNumber,
                eventList: [],
                genPubkey: genkey.publicKeyHex,
                memberGenkeyList: membersGenkey,
                metadata: metadata
            )
        }

        try await leaveGroupApi(groupId: id, params: params)
        /* For a group I am no longer in, remove all local group members including myself */
        try groupMemberOpr.deleteAll(id: id)

        /* If I left the group myself, insert a local leave message */
        try? appendLeaveMsg(groupId: id)
    }

    // MARK: - Private Helper

    /// Prepare the complete data required for adding members
    /// - Parameters:
    ///  - groupId: group id
    ///  - newMembers: members to add, must be non-empty
    func prepareAddMemberData(
        groupId: String,
        newMembers: [String]
    ) async throws -> (
        genkey: KeyPair,
        memberGenkeyList: [GroupChatMemberEncryptedGenkey],
        metadata: GroupChatMetadataForUpdateGenkey,
        versionNumber: GroupVersionNumber,
        eventList: [String],
        nostrEvents: [NostrEvent]
    ) {
        let groupVersionNumber = GroupHelper.groupVersionNumber(for: groupId)
        // Validate that newMembers is not empty
        guard newMembers.count > 0 else {
            throw GroupServiceError.addMemberEmpty
        }
        /* genkey */
        let genkey = GroupTool.createGroupKey()

        /* member */
        let oldMembers = groupMemberOpr.find(id: groupId)
        var allMemberSet = Set<String>()
        oldMembers.forEach { allMemberSet.insert($0.pubkey) }
        newMembers.forEach { allMemberSet.insert($0) }
        let allMembers = Array(allMemberSet)

        let membersGenkeyWithoutAction = try generateMemberEncryptedGenkey(
            encryptKey: keypair,
            genkey: genkey,
            members: allMembers
        )

        // Add the action field to the new members
        let membersGenkey: [GroupChatMemberEncryptedGenkey] = membersGenkeyWithoutAction.map { item in
            if newMembers.contains(item.pubkey) {
                return GroupChatMemberEncryptedGenkey(
                    pubkey: item.pubkey,
                    encryptedKey: item.encryptedKey,
                    action: .add
                )
            }
            return item
        }

        /* metadata */
        let metadata = try encryptCurrentMetadata(for: groupId, with: genkey)

        /* event list */
        var eventList: [String] = []
        var nostrEvents: [NostrEvent] = []
        let memberAddedMsgEvent = try createMemberAddedMsgEvent(
            groupId: groupId,
            genkey: genkey,
            addedMembers: newMembers,
            createdAt: await Int64(AppDelegate.currentTimestamp)
        )
        nostrEvents.append(memberAddedMsgEvent)
        if let eventString = memberAddedMsgEvent.toJsonString() {
            eventList.append(eventString)
        }

        return (genkey, membersGenkey, metadata, groupVersionNumber, eventList, nostrEvents)
    }
}
