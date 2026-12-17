//
//  GroupService+Manager.swift
//  MOSS
//

import MossClientDB
import MossNostrKit

extension GroupService {
    /// Create a group
    /// - Parameters:
    ///   - members selectedMembers: selected members, excluding the creator
    func createGroupV2(
        name: String,
        avatarURL: URL? = nil,
        members selectedMembers: [String],
        requireReview: Bool
    ) async throws -> GroupMetadataEntity {
        let founder = keypair.publicKeyHex
        let (id, seed) = GroupTool.createGroupIdAndSeed(owner: founder)

        /* genkey */
        // Create the genkey
        let genkey = GroupTool.createGroupKey()

        /* member */
        let allMembers = [founder] + selectedMembers
        let membersGenkey = try generateMemberEncryptedGenkey(
            encryptKey: keypair,
            genkey: genkey,
            members: allMembers
        )

        /* metadata */
        var metadata = try GroupHelper.createGroupMetadataParams(
            name: name,
            avatarURL: avatarURL,
            requireReview: requireReview,
            encryptWith: genkey
        )

        /* If review is off, generate the genkey encrypted with the client key */
        if requireReview == false {
            let clientEncryptedGenkey = try generateClientEncryptedGenkey(genkey: genkey)
            metadata.encryptedGenkeyWithClientKey = clientEncryptedGenkey
        }

        /* event list */
        var eventList: [String] = []
        var nostrEvents: [NostrEvent] = []
        /* Group creation notification message kind=1059 #k=3042 msg_type=10 */
        let groupCreatedMsgEventCreatedAt = await Int64(AppDelegate.currentTimestamp)
        let groupCreatedMsgEvent = try createGroupCreatedMsgEvent(
            groupId: id,
            genkey: genkey,
            groupName: name,
            createdAt: groupCreatedMsgEventCreatedAt
        )
        nostrEvents.append(groupCreatedMsgEvent)
        if let eventString = groupCreatedMsgEvent.toJsonString() {
            eventList.append(eventString)
        }

        /* Add-members notification message kind=1059 #k=3042 msg_type=10 */
        // Make the add-members notification timestamp later than the group-creation notification timestamp
        let memberAddedMsgEventCreatedAt = groupCreatedMsgEventCreatedAt + 1
        let memberAddedMsgEvent = try createMemberAddedMsgEvent(
            groupId: id,
            genkey: genkey,
            addedMembers: allMembers,
            createdAt: memberAddedMsgEventCreatedAt
        )
        nostrEvents.append(memberAddedMsgEvent)
        if let eventString = memberAddedMsgEvent.toJsonString() {
            eventList.append(eventString)
        }

        let params = GroupChatCreateParams(
            seed: seed,
            genPubkey: genkey.publicKeyHex,
            memberGenkeyList: membersGenkey,
            metadata: metadata,
            eventList: eventList
        )

        let response = try await apiService.createGroup(params: params)

        let metadataEntity = try handleCreateGroup(response)

        publishEvents(nostrEvents)

        return metadataEntity
    }

    /// Dissolve a group
    func disbandGroup(groupId: String) async throws {
        let groupVersionNumber = GroupHelper.groupVersionNumber(for: groupId)
        // Query the latest genkey
        let genkey = try GroupHelper.getNewestGenkey(groupId)
        // Group dissolved notification message
        let noticeEvent = try buildDisbandedEvent(keyPair: keypair, id: groupId, genkey: genkey, founder: self.userName)

        var eventList: [String] = []
        if let eventString = noticeEvent.toJsonString() {
            eventList.append(eventString)
        }

        // API call
        let params = GroupChatDisbandRequestParams(versionNumber: groupVersionNumber, eventList: eventList)
        let response = try await groupDisbandApi(groupId: groupId, params: params)
        // Dispatch the local event
        publishEvents([noticeEvent])
        // Update DB
        try dbCoordinator.handleDisbandGroup(response)
    }

    /// Initiate an owner transfer
    func changeGroupOwner(groupId: String, targetPubkey: String) async throws {
        let groupVersionNumber = GroupHelper.groupVersionNumber(for: groupId)
        let createdAt = Int64(Date().currentTimeMillis)
        let ownerSign = try GroupTool.buildSignatureMessage(keyPair: keypair, purpose: .groupOwnerPubkey(targetPubkey), groupId: groupId, createdAt: createdAt)
        let params = GroupChatChangeOwnerRequestParams(versionNumber: groupVersionNumber, targetPubkey: targetPubkey, ownerSig: ownerSign, createdAt: createdAt)
        let response = try await groupChangeOwnerApi(groupId: groupId, params: params)
        // Update DB
        dbCoordinator.handleApplyChangeOwner(responses: [response])
    }

    /// Cancel an owner transfer
    func cancelChangeGroupOwner(groupId: String, applyId: String) async throws {
        let groupVersionNumber = GroupHelper.groupVersionNumber(for: groupId)
        let params = GroupChatChangeOwnerActionRequestParams(versionNumber: groupVersionNumber, action: .cancel)
        try await cancelGroupChangeOwnerApi(groupId: groupId, applyId: applyId, params: params)
        dbCoordinator.removeApplyChangeOwnerInfo(groupId: groupId, applyId: applyId)
    }

    /// Reject an owner transfer
    func rejectChangeGroupOwner(groupId: String, applyId: String) async throws {
        let groupVersionNumber = GroupHelper.groupVersionNumber(for: groupId)
        let params = GroupChatChangeOwnerActionRequestParams(versionNumber: groupVersionNumber, action: .reject)
        try await rejectGroupChangeOwnerApi(groupId: groupId, applyId: applyId, params: params)
        dbCoordinator.removeApplyChangeOwnerInfo(groupId: groupId, applyId: applyId)
    }

    /// Accept an owner transfer
    func acceptChangeGroupOwner(groupId: String, applyId: String) async throws {
        let groupVersionNumber = GroupHelper.groupVersionNumber(for: groupId)
        var params = GroupChatChangeOwnerActionRequestParams(versionNumber: groupVersionNumber, action: .accept)
        // Generate a new genkey
        let genkey = GroupTool.createGroupKey()
        params.genPubkey = genkey.publicKeyHex
        // Get the current group member list
        let memberEntities = groupMemberOpr.find(id: groupId)
        let memberPubkeys = memberEntities.map { $0.pubkey }
        let membersGenkey = try generateMemberEncryptedGenkey(
            encryptKey: keypair,
            genkey: genkey,
            members: memberPubkeys
        )
        params.memberGenkeyList = membersGenkey
        params.metadata = try encryptCurrentMetadata(for: groupId, with: genkey)
        // Owner transfer succeeded notification message
        let newOwnerPubkey = keypair.publicKeyHex
        let newOwnerName = groupMemberOpr.findGroupUserName(groupId: groupId, pubkey: newOwnerPubkey)
        let noticeEvent = try buildChangeOwnerEvent(keyPair: keypair, id: groupId, genkey: genkey, newOwnerPubkey: keypair.publicKeyHex, newOwnerName: newOwnerName)

        var eventList: [String] = []
        if let eventString = noticeEvent.toJsonString() {
            eventList.append(eventString)
        }

        params.eventList = eventList

        let response = try await acceptGroupChangeOwnerApi(groupId: groupId, applyId: applyId, params: params)
        dbCoordinator.removeApplyChangeOwnerInfo(groupId: groupId, applyId: applyId)
        try await groupService?.handleMemberCommonData(response)
    }
}
