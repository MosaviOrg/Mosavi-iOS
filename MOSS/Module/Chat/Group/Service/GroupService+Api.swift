//
//  GroupService+Api.swift
//  MOSS
//

import MossClientCore

extension GroupService {

    // MARK: - Group Operation

    /// Update group metadata
    func updateGroupMetadataApi(
        groupId: String,
        params: GroupChatUpdateMetadataRequestParams
    ) async throws -> GroupChatUpdateMetadataResponse {
        return try await handleApiRequest(groupId: groupId) {
            try await apiService.updateGroupMetadata(groupId: groupId, params: params)
        }
    }

    /// A group member updates their own group nickname
    func groupMemberUpdateAliasApi(
        groupId: String,
        params: GroupChatUpdateMemberAliasRequestParams
    ) async throws -> GroupChatMemberCommonResponseData {
        return try await handleApiRequest(groupId: groupId) {
            try await apiService.groupMemberUpdateAlias(groupId: groupId, params: params)
        }
    }

    /// Dissolve a group
    func groupDisbandApi(
        groupId: String,
        params: GroupChatDisbandRequestParams
    ) async throws -> GroupChatDisbandResponse {
        return try await handleApiRequest(groupId: groupId) {
            try await apiService.groupDisband(groupId: groupId, params: params)
        }
    }

    /// Initiate an owner transfer
    func groupChangeOwnerApi(
        groupId: String,
        params: GroupChatChangeOwnerRequestParams
    ) async throws -> GroupChatApplyChangeOwnerResponse {
        try await handleApiRequest(groupId: groupId) {
            try await apiService.groupChangeOwner(groupId: groupId, params: params)
        }
    }

    /// Cancel a group owner transfer
    func cancelGroupChangeOwnerApi(
        groupId: String,
        applyId: String,
        params: GroupChatChangeOwnerActionRequestParams
    ) async throws {
        try await handleApiRequest(groupId: groupId) {
            try await apiService.cancelGroupChangeOwner(groupId: groupId, applyId: applyId, params: params)
        }
    }

    /// Reject a group owner transfer
    func rejectGroupChangeOwnerApi(
        groupId: String,
        applyId: String,
        params: GroupChatChangeOwnerActionRequestParams
    ) async throws {
        try await handleApiRequest(groupId: groupId) {
            try await apiService.rejectGroupChangeOwner(groupId: groupId, applyId: applyId, params: params)
        }
    }

    /// Accept a group owner transfer
    func acceptGroupChangeOwnerApi(
        groupId: String,
        applyId: String,
        params: GroupChatChangeOwnerActionRequestParams
    ) async throws -> GroupChatChangeOwnerResponse {
        return try await handleApiRequest(groupId: groupId) {
            try await apiService.acceptGroupChangeOwner(groupId: groupId, applyId: applyId, params: params)
        }
    }

    // MARK: - Group Member

    /// Add admins
    func addGroupAdminsApi(
        groupId: String,
        params: GroupChatUpdateAdminRequestParams
    ) async throws -> GroupChatUpdateAdminResponse {
        return try await handleApiRequest(groupId: groupId) {
            try await apiService.addGroupAdmins(groupId: groupId, params: params)
        }
    }

    /// Remove admins
    func removeGroupAdminsApi(
        groupId: String,
        params: GroupChatUpdateAdminRequestParams
    ) async throws -> GroupChatUpdateAdminResponse {
        return try await handleApiRequest(groupId: groupId) {
            try await apiService.removeGroupAdmins(groupId: groupId, params: params)
        }
    }

    /// Add group members
    func addGroupMembersApi(
        groupId: String,
        params: GroupChatUpdateMemberRequestParams
    ) async throws -> GroupChatMemberCommonResponseData {
        return try await handleApiRequest(groupId: groupId) {
            try await apiService.addGroupMembers(groupId: groupId, params: params)
        }
    }

    /// Remove group members
    func removeGroupMembersApi(
        groupId: String,
        params: GroupChatUpdateMemberRequestParams
    ) async throws -> GroupChatMemberCommonResponseData {
        return try await handleApiRequest(groupId: groupId) {
            try await apiService.removeGroupMembers(groupId: groupId, params: params)
        }
    }

    /// Update group genkey
    func updateGroupGenkeyApi(
        groupId: String,
        params: GroupChatUpdateGenkeyRequestParams
    ) async throws -> GroupChatUpdateGenkeyResponse {
        return try await handleApiRequest(groupId: groupId) {
            try await apiService.updateGroupGenkey(groupId: groupId, params: params)
        }
    }

    /// Invite group members
    func inviteGroupMembersApi(
        groupId: String,
        params: GroupChatInviteMemberRequestParams
    ) async throws -> GroupChatMemberCommonResponseData {
        return try await handleApiRequest(groupId: groupId) {
            try await apiService.inviteGroupMembers(groupId: groupId, params: params)
        }
    }

    /// Apply to join a group via the new API
    func joinGroupApi(
        groupId: String,
        params: GroupChatJoinRequestParams
    ) async throws -> GroupChatJoinMemberResponse {
        return try await handleApiRequest(groupId: groupId) {
            try await apiService.joinGroup(groupId: groupId, params: params)
        }
    }

    /// When joining by QR code and group review is off, the user joins directly; this API submits the genkey to the server
    func submitEncryptedGenkeyForJoinGroupApi(
        groupId: String,
        params: GroupChatJoinGenkeyRequestParams
    ) async throws -> GroupChatMemberCommonResponseData {
        return try await handleApiRequest(groupId: groupId) {
            try await apiService.submitEncryptedGenkeyForJoinGroup(groupId: groupId, params: params)
        }
    }

    /// Leave a group
    func leaveGroupApi(
        groupId: String,
        params: GroupChatLeaveGroupRequestParams
    ) async throws {
        try await handleApiRequest(groupId: groupId) {
            try await apiService.leaveGroup(groupId: groupId, params: params)
        }
    }

    // MARK: - JoinRequest

    /// Join request list
    func groupJoinRequestListApi(
        groupId: String,
        page: Int = 1,
        pageSize: Int = 20
    ) async throws -> GroupJoinRequestListResponse {
        return try await handleApiRequest(groupId: groupId) {
            try await apiService.groupJoinRequestList(groupId: groupId, page: page, pageSize: pageSize)
        }
    }

    /// Owner/admin handles join requests
    func groupJoinRequestHandleApi(
        groupId: String,
        params: GroupJoinRequestHandleRequestParams
    ) async throws -> GroupChatMemberCommonResponseData? {
        return try await handleApiRequest(groupId: groupId) {
            try await apiService.groupJoinRequestHandle(groupId: groupId, params: params)
        }
    }

    // MARK: - Error Handler

    /// Unified API request error handling function
    /// - Parameters:
    ///   - groupId: group ID
    ///   - apiCall: async API request closure
    /// - Returns: the return value of the API request
    /// - Throws: the corresponding error for each error type
    private func handleApiRequest<T>(groupId: String, _ apiCall: () async throws -> T) async throws -> T {
        do {
            return try await apiCall()
        } catch {
            await handleApiServiceError(groupId: groupId, error: error)
            throw error
        }
    }

    private func handleApiServiceError(groupId: String, error: Error) async {
        let apiCode = error.mossApiCode
        // Version mismatch, sync data
        switch apiCode {
        case .groupVersionMismatch, .groupPermissionDenied:
            await syncData(groupId: groupId, isMemberCountMismatch: false)
        case .groupMemberCountMismatch:
            await syncData(groupId: groupId, isMemberCountMismatch: true)
        default:
            return
        }
    }

    /// Sync group data
    /// - Parameters:
    ///  - groupId: group ID
    ///  - isMemberCountMismatch: whether the sync is caused by a member count mismatch; if so, memberVer is manually set to 0
    private func syncData(groupId: String, isMemberCountMismatch: Bool) async {
        var versionNumber = GroupHelper.groupVersionNumber(for: groupId)
        if isMemberCountMismatch {
            versionNumber = .init(
                memberVer: 0,
                genkeyVer: versionNumber.genkeyVer,
                metadataVer: versionNumber.metadataVer
            )
        }
        do {
            let response = try await apiService.syncGroupData(groupId: groupId, versionNumber: versionNumber)
            try handleSyncGenkey(groupId: groupId, genkeyList: response.genkeyList)
            try handleSyncMetadata(
                groupId: groupId,
                versionNumber: response.versionNumber,
                owner: response.owner,
                metadata: response.metadata,
                adminList: response.adminList
            )
            try handleSyncMembers(groupId: groupId, memberList: response.memberList, isClearOldMembers: isMemberCountMismatch)
        } catch {
            MSLogger.error("<<GroupService>> Sync group data failed for groupId: \(groupId), error: \(error)")
        }
    }
}
