//
//  MossApiService+Channel.swift
//  MOSS
//

import MossClientNet

extension MossApiService {
    // MARK: - Channel Operation

    /// Create channel
    func createChannel(params: ChannelCreateRequestParams) async throws -> ChannelCreateResponse {
        let api = MossChannelApi(type: .createChannel(params: params))
        let data: ChannelCreateResponse = try await fetchData(api)
        return data
    }

    /// Fetch my channel list
    func listMyChannels(params: ChannelMyListRequestParams) async throws -> ChannelMyListResponseData {
        let api = MossChannelApi(type: .myChannelList(params: params))
        let data: ChannelMyListResponseData = try await fetchData(api)
        return data
    }

    /// Get channel info
    func getChannel(channelId: String) async throws -> ChannelGetResponseData {
        let api = MossChannelApi(type: .getChannel(channelId: channelId))
        let data: ChannelGetResponseData = try await fetchData(api)
        return data
    }

    /// Edit channel info
    func updateChannel(
        channelId: String,
        params: ChannelUpdateRequestParams
    ) async throws -> ChannelUpdateResponse {
        let api = MossChannelApi(type: .updateChannel(channelId: channelId, params: params))
        let data: ChannelUpdateResponse = try await fetchData(api)
        return data
    }

    /// Dissolve channel
    func disbandChannel(channelId: String) async throws -> ChannelDisbandResponseData {
        let api = MossChannelApi(type: .disbandChannel(channelId: channelId))
        let data: ChannelDisbandResponseData = try await fetchData(api)
        return data
    }

    /// Initiate channel owner transfer
    func transferChannelOwner(
        channelId: String,
        params: ChannelTransferOwnerRequestParams
    ) async throws -> ChannelTransferOwnerResponseData {
        let api = MossChannelApi(type: .transferOwner(channelId: channelId, params: params))
        let data: ChannelTransferOwnerResponseData = try await fetchData(api)
        return data
    }

    /// Handle channel owner transfer
    func transferChannelOwnerAction(
        channelId: String,
        applyId: String,
        params: ChannelTransferOwnerActionRequestParams
    ) async throws -> ChannelTransferOwnerResponseData {
        let api = MossChannelApi(type: .transferOwnerAction(channelId: channelId, applyId: applyId, params: params))
        let data: ChannelTransferOwnerResponseData = try await fetchData(api)
        return data
    }

    // MARK: - Channel Notice

    /// Get channel notification list (the server marks them as read synchronously)
    func channelNoticeList() async throws -> ChannelNoticeListResponseData {
        let api = MossChannelApi(type: .channelNoticeList)
        let data: ChannelNoticeListResponseData = try await fetchData(api)
        return data
    }

    /// Delete all channel notifications
    @discardableResult
    func deleteAllChannelNotices() async throws -> ChannelNoticeDeleteResponseData {
        let params = ChannelNoticeDeleteRequestParams(noticeIds: [])
        let api = MossChannelApi(type: .deleteChannelNotices(params: params))
        let data: ChannelNoticeDeleteResponseData = try await fetchData(api)
        return data
    }

    /// Delete a single channel notification
    @discardableResult
    func deleteChannelNotice(noticeId: String) async throws -> ChannelNoticeDeleteResponseData {
        let params = ChannelNoticeDeleteRequestParams(noticeIds: [noticeId])
        let api = MossChannelApi(type: .deleteChannelNotices(params: params))
        let data: ChannelNoticeDeleteResponseData = try await fetchData(api)
        return data
    }

    // MARK: - Channel Member

    /// Join channel
    func joinChannel(
        channelId: String,
        params: ChannelJoinRequestParams
    ) async throws -> ChannelJoinResponse {
        let api = MossChannelApi(type: .joinChannel(channelId: channelId, params: params))
        let data: ChannelJoinResponse = try await fetchData(api)
        return data
    }

    /// Leave channel voluntarily
    func quitChannel(channelId: String) async throws -> ChannelQuitResponseData {
        let api = MossChannelApi(type: .quitChannel(channelId: channelId))
        let data: ChannelQuitResponseData = try await fetchData(api)
        return data
    }

    /// Update my nickname in the channel
    func updateMyAlias(
        channelId: String,
        params: ChannelUpdateMyAliasRequestParams
    ) async throws {
        let api = MossChannelApi(type: .updateMyAlias(channelId: channelId, params: params))
        try await execute(api)
    }

    /// Leave invisible mode in the channel
    func disableMyHiddenInChannel(channelId: String) async throws {
        let params = ChannelDisableMyHiddenRequestParams()
        let api = MossChannelApi(type: .disableMyHidden(channelId: channelId, params: params))
        try await execute(api)
    }

    /// Query channel-level features of address book contacts
    func listChannelContacts(
        channelId: String,
        params: ChannelContactListRequestParams
    ) async throws -> ChannelContactListResponseData {
        let api = MossChannelApi(type: .contactList(channelId: channelId, params: params))
        let data: ChannelContactListResponseData = try await fetchData(api)
        return data
    }

    /// Query channel member list
    func listChannelMembers(
        channelId: String,
        params: ChannelMemberListRequestParams
    ) async throws -> ChannelMemberListResponseData {
        let api = MossChannelApi(type: .memberList(channelId: channelId, params: params))
        let data: ChannelMemberListResponseData = try await fetchData(api)
        return data
    }

    /// Invite channel members
    func inviteChannelMembers(
        channelId: String,
        params: ChannelInviteMembersRequestParams
    ) async throws -> ChannelInviteMembersResponseData {
        let api = MossChannelApi(type: .inviteMembers(channelId: channelId, params: params))
        let data: ChannelInviteMembersResponseData = try await fetchData(api)
        return data
    }

    /// Remove channel members
    func removeChannelMembers(
        channelId: String,
        params: ChannelRemoveMembersRequestParams
    ) async throws -> ChannelRemoveMembersResponseData {
        let api = MossChannelApi(type: .removeMembers(channelId: channelId, params: params))
        let data: ChannelRemoveMembersResponseData = try await fetchData(api)
        return data
    }

    /// Add channel admins
    func addChannelAdmins(
        channelId: String,
        params: ChannelAddAdminsRequestParams
    ) async throws -> ChannelAddAdminsResponseData {
        let api = MossChannelApi(type: .addAdmins(channelId: channelId, params: params))
        let data: ChannelAddAdminsResponseData = try await fetchData(api)
        return data
    }

    /// Remove channel admins
    func removeChannelAdmins(
        channelId: String,
        params: ChannelRemoveAdminsRequestParams
    ) async throws -> ChannelRemoveAdminsResponseData {
        let api = MossChannelApi(type: .removeAdmins(channelId: channelId, params: params))
        let data: ChannelRemoveAdminsResponseData = try await fetchData(api)
        return data
    }

    /// Add to channel blacklist
    func addChannelBlacklist(
        channelId: String,
        params: ChannelAddBlacklistRequestParams
    ) async throws -> ChannelAddBlacklistResponseData {
        let api = MossChannelApi(type: .addBlacklist(channelId: channelId, params: params))
        let data: ChannelAddBlacklistResponseData = try await fetchData(api)
        return data
    }

    /// Query channel blacklist
    func listChannelBlacklist(
        channelId: String,
        params: ChannelBlacklistListRequestParams
    ) async throws -> ChannelBlacklistListResponseData {
        let api = MossChannelApi(type: .blacklistList(channelId: channelId, params: params))
        let data: ChannelBlacklistListResponseData = try await fetchData(api)
        return data
    }

    /// Remove from channel blacklist
    func removeChannelBlacklist(
        channelId: String,
        params: ChannelRemoveBlacklistRequestParams
    ) async throws {
        let api = MossChannelApi(type: .removeBlacklist(channelId: channelId, params: params))
        try await execute(api)
    }
}
