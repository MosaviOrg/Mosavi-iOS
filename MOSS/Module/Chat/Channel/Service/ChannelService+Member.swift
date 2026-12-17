//
//  ChannelService+Member.swift
//  MOSS
//

import MossClientDB
import Foundation
import MossNostrKit

extension ChannelService {
    /// Expose the current user's identity within the channel.
    func revealIdentity(channelId: String) async throws {
        guard let selfMemberEntity = ChannelMemberOpr.shared.findSelf(channelId: channelId) else {
            throw ChannelServiceError.invalidInput
        }
        guard selfMemberEntity.isHidden else {
            return
        }

        try await apiService.disableMyHiddenInChannel(channelId: channelId)
        try dbCoordinator.updateMemberHidden(
            channelId: channelId,
            pubkey: keypair.publicKeyHex,
            alias: selfMemberEntity.alias,
            isHidden: false
        )
    }

    /// Query the address book's state in the current channel
    func listChannelContacts(
        channelId: String,
        pubkeys: [String]
    ) async throws -> ChannelContactListResponseData {
        guard !pubkeys.isEmpty else {
            return ChannelContactListResponseData(list: [])
        }
        let params = ChannelContactListRequestParams(pubkeys: pubkeys)
        return try await apiService.listChannelContacts(
            channelId: channelId,
            params: params
        )
    }

    /// Query channel member list
    func listChannelMembers(
        channelId: String,
        params: ChannelMemberListRequestParams
    ) async throws -> ChannelMemberListResponseData {
        return try await apiService.listChannelMembers(
            channelId: channelId,
            params: params
        )
    }

    /// Update my nickname in the channel
    func updateMemberAlias(channelId: String, alias: String) async throws {
        guard ChannelMetadataOpr.shared.find(id: channelId) != nil else {
            throw ChannelServiceError.channelNotFound
        }
        let params = ChannelUpdateMyAliasRequestParams(alias: alias)
        try await apiService.updateMyAlias(channelId: channelId, params: params)

        try dbCoordinator.updateMemberAlias(
            channelId: channelId,
            pubkey: keypair.publicKeyHex,
            alias: alias
        )
    }

    /// Add channel members
    func addMember(
        id channelId: String,
        members pubkeyList: [String],
        eventList: [NostrEvent] = []
    ) async throws {
        guard ChannelMetadataOpr.shared.find(id: channelId) != nil else {
            throw ChannelServiceError.channelNotFound
        }

        guard !pubkeyList.isEmpty else {
            return
        }

        let params = ChannelInviteMembersRequestParams(
            pubkeys: pubkeyList,
            eventList: eventList
        )
        let response = try await apiService.inviteChannelMembers(channelId: channelId, params: params)
        _ = try dbCoordinator.upsertChannelMetadata(response.metadata)
    }

    /// Remove channel members
    func removeMember(
        id channelId: String,
        members pubkeyList: [String]
    ) async throws {
        guard ChannelMetadataOpr.shared.find(id: channelId) != nil else {
            throw ChannelServiceError.channelNotFound
        }
        guard !pubkeyList.isEmpty else {
            return
        }

        let params = ChannelRemoveMembersRequestParams(pubkeys: pubkeyList)
        let response = try await apiService.removeChannelMembers(channelId: channelId, params: params)
        _ = try dbCoordinator.upsertChannelMetadata(response.metadata)
    }

    /// Add channel admins
    func addAdmin(
        channelId: String,
        admins pubkeyList: [String]
    ) async throws {
        guard ChannelMetadataOpr.shared.find(id: channelId) != nil else {
            throw ChannelServiceError.channelNotFound
        }
        guard !pubkeyList.isEmpty else {
            return
        }

        let params = ChannelAddAdminsRequestParams(pubkeys: pubkeyList)
        let response = try await apiService.addChannelAdmins(channelId: channelId, params: params)
        let succeededPubkeys = response.succeeded
        guard !succeededPubkeys.isEmpty else {
            return
        }
        try dbCoordinator.applyAddedAdmins(
            channelId: channelId,
            succeededPubkeys: succeededPubkeys
        )
    }

    /// Remove channel admins
    func removeAdmin(
        channelId: String,
        admins pubkeyList: [String]
    ) async throws {
        guard ChannelMetadataOpr.shared.find(id: channelId) != nil else {
            throw ChannelServiceError.channelNotFound
        }
        guard !pubkeyList.isEmpty else {
            return
        }

        let params = ChannelRemoveAdminsRequestParams(pubkeys: pubkeyList)
        let response = try await apiService.removeChannelAdmins(channelId: channelId, params: params)
        let succeededPubkeys = response.succeeded
        guard !succeededPubkeys.isEmpty else {
            return
        }
        try dbCoordinator.applyRemovedAdmins(
            channelId: channelId,
            succeededPubkeys: succeededPubkeys
        )
    }

    /// Leave channel
    func leaveChannel(id channelId: String) async throws {
        guard ChannelMetadataOpr.shared.find(id: channelId) != nil else {
            throw ChannelServiceError.channelNotFound
        }
        guard ChannelMemberOpr.shared.findSelf(channelId: channelId) != nil else {
            throw ChannelServiceError.invalidInput
        }

        let response = try await apiService.quitChannel(channelId: channelId)
        _ = try dbCoordinator.upsertChannelMetadata(response.metadata)

        try dbCoordinator.applyChannelSessionRemoved(channelId: channelId, pubkey: keypair.publicKeyHex)
    }
}
