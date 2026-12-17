//
//  GroupService+Join.swift
//  MOSS
//

import MossClientNet

import MossNostrKit

extension GroupService {

    /// Get the latest join application timestamp of a group
    func latestJoinRequestTime(for groupId: String) -> Int64 {
        let applyInfo = dbCoordinator.applyInfoData[groupId]
        return applyInfo?.latestApplyAt ?? 0
    }

    /// Whether a group has unread join applications
    func unreadJoinRequest(for groupId: String, lastReadApplyAt: Int64? = nil) -> Bool {
        let applyInfo = dbCoordinator.applyInfoData[groupId]
        guard let applyInfo, applyInfo.pendingCount > 0 else {
            return false
        }
        if let lastReadApplyAt {
            // If the latest application time is later than the read apply time, there are unread applications
            return applyInfo.latestApplyAt > lastReadApplyAt
        } else {
            return true
        }
    }

    /// Count join applications of a group
    func countJoinRequests(for groupId: String) -> Int {
        let applyInfo = dbCoordinator.applyInfoData[groupId]
        return applyInfo?.pendingCount ?? 0
    }

    // MARK: - Public

    /// Join a group by scanning a QR code or tapping a group card
    /// 1. If the group has review enabled, return the result directly
    /// 2. If the group has review disabled, get encryptedGenkeyWithClientKey,
    /// 3. Submit the re-encrypted genkey to the server
    func requestToJoinGroupV2(
        id: String,
        createdAt: Int64,
        sharedPubkey: String,
        version: String,
        sig: String
    ) async throws -> GroupChatJoinGroupResult {
        let params = GroupChatJoinRequestParams(
            sharedPubkey: sharedPubkey,
            createdAt: createdAt,
            version: version,
            sig: sig
        )
        let apiService = MossApiService(keyPair: keypair)
        let response: GroupChatJoinMemberResponse
        do {
            response = try await apiService.joinGroup(groupId: id, params: params)
        } catch {
            let apiCode = error.mossApiCode
            // For errors such as an expired QR code or a full group, return the corresponding result directly
            switch apiCode {
            case .joinGroupInvalidQRCode:
                // QR code expired
                return .invalid
            case .groupMemberLimitExceeded:
                // Group member limit reached
                return .memberLimitExceeded
            default:
                throw error
            }
        }

        if response.state == .applied {
            return .requireReview
        }

        if response.state == .joined {
            let groupId = response.groupId
            let owner = response.owner
            let metadata = response.metadata
            let versionNumber = response.versionNumber
            let genkey = response.genkey
            let adminList = response.adminList
            if let groupId, let owner, let metadata, let versionNumber, let genkey, let adminList {
                let joinGroupData = GroupChatMemberCommonResponseData(
                    versionNumber: versionNumber,
                    groupId: groupId,
                    owner: owner,
                    metadata: metadata,
                    adminList: adminList,
                    memberList: nil,
                    genkey: genkey
                )

                try await handleMemberCommonData(joinGroupData)
                // Time of joining the group
                joinGroupCheckPoint(groupId: groupId)

                return .success
            } else {
                ChatELog("Missing fields in join group response for group \(id)")
                throw GroupServiceError.invalidResponseData
            }
        }

        guard let versionNumber = response.versionNumber, let encryptedGenkeyWithClientKey = response.genkey else {
            /* Group review is off, but required fields were not returned */
            ChatELog("Missing versionNumber or genkey in join group response for group \(id)")
            return .invalid
        }

        /* Group review is off, encryptedGenkeyWithClientKey obtained successfully */
        // Decrypt the genkey
        let clientKey = try AppTool.getClientKey()
        let genPrivateKey = try decrypt(
            payload: encryptedGenkeyWithClientKey.encryptedKey,
            privateKeyA: clientKey.privateKeyHex,
            publicKeyB: encryptedGenkeyWithClientKey.encryptPubkey
        )
        guard let genkey = KeyPair(privateKeyHex: genPrivateKey) else {
            ChatELog("Failed to create KeyPair from decrypted join group key for group \(id)")
            return .invalid
        }

        let joinResult = try await submitGenkeyForJoinGroup(id: id, genkeyVer: versionNumber.genkeyVer, genkey: genkey)
        return joinResult
    }

    /// Handle join applications (owner/admin)
    /// - Parameters:
    ///   - id: group ID
    ///   - approvedMembers: members approved to join
    ///   - rejectedMembers: members rejected from joining
    func handleJoinRequests(
        groupId id: String,
        approvedMembers: [String],
        rejectedMembers: [String]
    ) async throws {
        // Prepare data
        if approvedMembers.count > 0 {
            let (genkey, membersGenkey, metadata, groupVersionNumber, eventList, nostrEvents) = try await prepareAddMemberData(
                groupId: id,
                newMembers: approvedMembers
            )
            let params = GroupJoinRequestHandleRequestParams(
                versionNumber: groupVersionNumber,
                genPubkey: genkey.publicKeyHex,
                rejectList: rejectedMembers,
                memberGenkeyList: membersGenkey,
                metadata: metadata,
                eventList: eventList
            )
            let response = try await groupJoinRequestHandleApi(groupId: id, params: params)

            if let response {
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
            }
            publishEvents(nostrEvents)
        } else {
            // Only rejections, no DB or other operations needed
            let groupVersionNumber = GroupHelper.groupVersionNumber(for: id)
            let params = GroupJoinRequestHandleRequestParams(
                versionNumber: groupVersionNumber,
                genPubkey: nil,
                rejectList: rejectedMembers,
                memberGenkeyList: [],
                metadata: nil,
                eventList: []
            )
            _ = try await groupJoinRequestHandleApi(groupId: id, params: params)
        }
    }

    // MARK: - Private

    /// Step 3 of joining a group by QR code or group card
    private func submitGenkeyForJoinGroup(
        id: String,
        genkeyVer: Int,
        genkey: KeyPair
    ) async throws -> GroupChatJoinGroupResult {
        /* Re-encrypt the genkey with my own private key */
        let userKeyPair = keypair
        let encryptedGenPrivateKey = try GroupTool.encryptPlaintext(genkey.privateKeyHex, with: userKeyPair)
        let encryptedGenkey = GroupChatMemberEncryptedGenkey(
            pubkey: userKeyPair.publicKeyHex,
            encryptedKey: encryptedGenPrivateKey
        )
        /* genkeyVer */
        // groupVersionNumber uses the genkeyVer returned above
        let groupVersionNumber = GroupVersionNumber(
            memberVer: 1,
            genkeyVer: genkeyVer,
            metadataVer: 1
        )

        /* event list */
        var eventList: [String] = []
        var nostrEvents: [NostrEvent] = []
        /* Notification message for myself joining the group, kind=1059 #k=3042 msg_type=10 */
        let joinMsgEvent = try createJoinMsgEvent(
            groupId: id,
            genkey: genkey,
            pubkey: userKeyPair.publicKeyHex
        )
        nostrEvents.append(joinMsgEvent)
        if let eventString = joinMsgEvent.toJsonString() {
            eventList.append(eventString)
        }

        /* API request */
        let params = GroupChatJoinGenkeyRequestParams(
            versionNumber: groupVersionNumber,
            genPubkey: genkey.publicKeyHex,
            memberGenkey: encryptedGenkey,
            eventList: eventList
        )
        let response = try await submitEncryptedGenkeyForJoinGroupApi(groupId: id, params: params)

        try await handleMemberCommonData(response)

        publishEvents(nostrEvents)
        // After joining, sync chatting = true so the group appears in the conversation list
        joinGroupCheckPoint(groupId: id)

        return .success
    }
}
