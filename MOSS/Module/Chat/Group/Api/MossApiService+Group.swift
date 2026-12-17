//
//  MossApiService+Group.swift
//  MOSS
//

import MossClientNet

extension MossApiService {
    /// Get the bot's pubkey
    func getBotPubkey() async throws -> String {
        let api = MossGroupChatApi(type: .getBotPubkey)
        let data: GetBotPubkeyResponseData = try await fetchData(api)
        return data.nostrPubkey
    }

    // MARK: - Group Operation

    /// Create a group
    func createGroup(params: GroupChatCreateParams) async throws -> GroupChatCreateResponse {
        let api = MossGroupChatApi(type: .createGroup(params: params))
        let data: GroupChatCreateResponse = try await fetchData(api)
        return data
    }

    /// Update group metadata
    func updateGroupMetadata(
        groupId: String,
        params: GroupChatUpdateMetadataRequestParams
    ) async throws -> GroupChatUpdateMetadataResponse {
        let api = MossGroupChatApi(type: .updateGroupMetadata(groupId: groupId, params: params))
        let data: GroupChatUpdateMetadataResponse = try await fetchData(api)
        return data
    }

    /// Upgrade a group
    func groupUpgrade(params: GroupChatUpgradeRequestParams) async throws -> GroupChatUpgradeResponse {
        let api = MossGroupChatApi(type: .groupUpgrade(params: params))
        return try await fetchData(api)
    }

    /// A group member updates their own group nickname
    func groupMemberUpdateAlias(
        groupId: String,
        params: GroupChatUpdateMemberAliasRequestParams
    ) async throws -> GroupChatMemberCommonResponseData {
        let api = MossGroupChatApi(type: .updateMemberAlias(groupId: groupId, params: params))
        return try await fetchData(api)
    }

    /// Dissolve a group
    func groupDisband(
        groupId: String,
        params: GroupChatDisbandRequestParams
    ) async throws -> GroupChatDisbandResponse {
        let api = MossGroupChatApi(type: .disbandGroup(groupId: groupId, params: params))
        return try await fetchData(api)
    }

    /// Initiate an owner transfer
    func groupChangeOwner(
        groupId: String,
        params: GroupChatChangeOwnerRequestParams
    ) async throws -> GroupChatApplyChangeOwnerResponse {
        let api = MossGroupChatApi(type: .changeOwner(groupId: groupId, params: params))
        return try await fetchData(api)
    }

    /// Cancel a group owner transfer
    func cancelGroupChangeOwner(
        groupId: String,
        applyId: String,
        params: GroupChatChangeOwnerActionRequestParams
    ) async throws {
        let api = MossGroupChatApi(type: .changeOwnerAction(groupId: groupId, applyId: applyId, params: params))
        try await execute(api)
    }

    /// Reject a group owner transfer
    func rejectGroupChangeOwner(
        groupId: String,
        applyId: String,
        params: GroupChatChangeOwnerActionRequestParams
    ) async throws {
        let api = MossGroupChatApi(type: .changeOwnerAction(groupId: groupId, applyId: applyId, params: params))
        try await execute(api)
    }

    /// Accept a group owner transfer
    func acceptGroupChangeOwner(
        groupId: String,
        applyId: String,
        params: GroupChatChangeOwnerActionRequestParams
    ) async throws -> GroupChatChangeOwnerResponse {
        let api = MossGroupChatApi(type: .changeOwnerAction(groupId: groupId, applyId: applyId, params: params))
        return try await fetchData(api)
    }

    // MARK: - Group Member

    /// Add admins
    func addGroupAdmins(
        groupId: String,
        params: GroupChatUpdateAdminRequestParams
    ) async throws -> GroupChatUpdateAdminResponse {
        let api = MossGroupChatApi(type: .addGroupAdmins(groupId: groupId, params: params))
        let data: GroupChatUpdateAdminResponse = try await fetchData(api)
        return data
    }

    /// Remove admins
    func removeGroupAdmins(
        groupId: String,
        params: GroupChatUpdateAdminRequestParams
    ) async throws -> GroupChatUpdateAdminResponse {
        let api = MossGroupChatApi(type: .removeGroupAdmins(groupId: groupId, params: params))
        let data: GroupChatUpdateAdminResponse = try await fetchData(api)
        return data
    }

    /// Add group members
    func addGroupMembers(
        groupId: String,
        params: GroupChatUpdateMemberRequestParams
    ) async throws -> GroupChatMemberCommonResponseData {
        let api = MossGroupChatApi(type: .addGroupMembers(groupId: groupId, params: params))
        let data: GroupChatMemberCommonResponseData = try await fetchData(api)
        return data
    }

    /// Remove group members
    func removeGroupMembers(
        groupId: String,
        params: GroupChatUpdateMemberRequestParams
    ) async throws -> GroupChatMemberCommonResponseData {
        let api = MossGroupChatApi(type: .removeGroupMembers(groupId: groupId, params: params))
        let data: GroupChatMemberCommonResponseData = try await fetchData(api)
        return data
    }

    /// Update group genkey
    func updateGroupGenkey(
        groupId: String,
        params: GroupChatUpdateGenkeyRequestParams
    ) async throws -> GroupChatUpdateGenkeyResponse {
        let api = MossGroupChatApi(type: .updateGenkey(groupId: groupId, params: params))
        let data: GroupChatUpdateGenkeyResponse = try await fetchData(api)
        return data
    }

    /// Invite group members
    func inviteGroupMembers(
        groupId: String,
        params: GroupChatInviteMemberRequestParams
    ) async throws -> GroupChatMemberCommonResponseData {
        let api = MossGroupChatApi(type: .inviteGroupMembers(groupId: groupId, params: params))
        let data: GroupChatMemberCommonResponseData = try await fetchData(api)
        return data
    }

    /// Apply to join a group via the new API
    func joinGroup(
        groupId: String,
        params: GroupChatJoinRequestParams
    ) async throws -> GroupChatJoinMemberResponse {
        let api = MossGroupChatApi(type: .joinGroupV2(groupId: groupId, params: params))
        let data: GroupChatJoinMemberResponse = try await fetchData(api)
        return data
    }

    /// When joining by QR code and group review is off, the user joins directly; this API submits the genkey to the server
    func submitEncryptedGenkeyForJoinGroup(
        groupId: String,
        params: GroupChatJoinGenkeyRequestParams
    ) async throws -> GroupChatMemberCommonResponseData {
        let api = MossGroupChatApi(type: .submitGroupGenkey(groupId: groupId, params: params))
        let data: GroupChatMemberCommonResponseData = try await fetchData(api)
        return data
    }

    /// Leave a group
    func leaveGroup(
        groupId: String,
        params: GroupChatLeaveGroupRequestParams
    ) async throws {
        let api = MossGroupChatApi(type: .leaveGroup(groupId: groupId, params: params))
        try await execute(api)
    }

    // MARK: - Group List

    /// Get the group genkey list
    func groupGenkeyList(
        requestId: String,
        index: String?,
        info: [GroupChatPaginatedRequestParams.GroupInfo]?
    ) async throws -> GroupChatGenkeyListResponse {
        let params = GroupChatPaginatedRequestParams(requestId: requestId, index: index, groupList: info)
        let api = MossGroupChatApi(type: .groupGenkeyList(params: params))
        return try await fetchData(api)
    }

    /// Get the group metadata list
    func groupMetadataList(
        requestId: String,
        index: String?,
        info: [GroupChatPaginatedRequestParams.GroupInfo]?
    ) async throws -> GroupChatMetadataListResponse {
        let params = GroupChatPaginatedRequestParams(requestId: requestId, index: index, groupList: info)
        let api = MossGroupChatApi(type: .groupMetadataList(params: params))
        return try await fetchData(api)
    }

    /// Get the group member list
    func groupMemberList(
        requestId: String,
        index: String?,
        info: [GroupChatPaginatedRequestParams.GroupInfo]?
    ) async throws -> GroupChatMemberListResponse {
        let params = GroupChatPaginatedRequestParams(requestId: requestId, index: index, groupList: info)
        let api = MossGroupChatApi(type: .groupMemberList(params: params))
        let response: GroupChatMemberListResponse = try await fetchData(api)
        return response
    }

    /// Get the latest genkey list of groups
    func groupLatestGenkeyList() async throws -> GroupChatLatestGenkeyListResponse {
        let api = MossGroupChatApi(type: .groupLatestGenkeyList)
        return try await fetchData(api)
    }

    // MARK: - Group Notice

    /// Get the group notification list (the server also marks them as read)
    func groupNoticeList() async throws -> GroupChatNoticeListResponse {
        let api = MossGroupChatApi(type: .groupNoticeList)
        return try await fetchData(api)
    }

    /// Delete all group notifications
    @discardableResult
    func deleteAllGroupNotices() async throws -> GroupChatNoticeDeleteResponse {
        let params = GroupChatNoticeDeleteRequestParams(noticeIds: [])
        let api = MossGroupChatApi(type: .deleteGroupNotices(params: params))
        return try await fetchData(api)
    }

    /// Delete a single group notification
    @discardableResult
    func deleteGroupNotice(noticeId: String) async throws -> GroupChatNoticeDeleteResponse {
        let params = GroupChatNoticeDeleteRequestParams(noticeIds: [noticeId])
        let api = MossGroupChatApi(type: .deleteGroupNotices(params: params))
        return try await fetchData(api)
    }

    // MARK: - JoinRequest

    /// Join request list
    func groupJoinRequestList(
        groupId: String,
        page: Int = 1,
        pageSize: Int = 20
    ) async throws -> GroupJoinRequestListResponse {
        let params = GroupJoinRequestListRequestParams(groupId: groupId, page: page, pageSize: pageSize)
        let api = MossGroupChatApi(type: .joinRequestList(params: params))
        return try await fetchData(api)
    }

    /// Owner/admin handles join requests
    func groupJoinRequestHandle(
        groupId: String,
        params: GroupJoinRequestHandleRequestParams
    ) async throws -> GroupChatMemberCommonResponseData? {
        let api = MossGroupChatApi(type: .joinRequestHandle(groupId: groupId, params: params))
        if params.memberGenkeyList.count > 0 {
            return try await fetchData(api)
        } else {
            // If requests are only rejected, data may be returned empty
            try await execute(api)
            return nil
        }
    }

    // MARK: - Group sync data
    func syncGroupData(groupId: String, versionNumber: GroupVersionNumber) async throws -> GroupChatSyncResponseData {
        let api = MossGroupChatApi(type: .syncGroupData(groupId: groupId, versionNumber: versionNumber))
        let data: GroupChatSyncResponseData = try await fetchData(api)
        return data
    }
}
