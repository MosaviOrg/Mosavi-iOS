//
//  ChannelDBCoordinator+Metadata.swift
//  MOSS
//

import MossClientDB
import MossClientRelay

extension ChannelDBCoordinator {
    // MARK: - Metadata Handle

    /// Handle channel metadata snapshot changes:
    /// 1. Update channel metadata / Chat / Extension Chat
    /// 2. Handle local side effects of metadata changes such as dissolution in one place
    /// 3. If the push carries the latest owner/admin snapshot, sync the local role cache
    func handleMetadataAction(
        _ metadata: ChannelApiMetadata,
        memberList: [ChannelApiMember]? = nil
    ) throws {
        let oldMetadata = channelMetadataOpr.find(id: metadata.channelId)
        _ = try upsertChannelMetadata(metadata, syncChat: true)
        try handleMetadataUpdated(
            oldMetadata: oldMetadata,
            newMetadata: metadata
        )
        if let memberList, !metadata.disbanded {
            try upsertOwnerAdminSnapshot(
                channelId: metadata.channelId,
                memberList: memberList
            )
        }
    }

    // MARK: - Metadata Mutation

    /// Persist the full channel object: metadata + memberList, and activate the Chat conversation on demand.
    @discardableResult
    func upsertChannelDataAndChat(_ data: ChannelApiData, activateChat: Bool = false) throws -> ChannelMetadataEntity {
        let metadataEntity = try upsertChannelData(data)
        try syncChannelChat(
            metadata: data.metadata,
            chatting: activateChat ? true : nil,
            isHide: activateChat ? false : nil
        )
        return metadataEntity
    }

    /// Update channel data from the metadata snapshot only (memberList is not handled); Chat / Extension Chat can be synced on demand.
    @discardableResult
    func upsertChannelMetadata(
        _ metadata: ChannelApiMetadata,
        syncChat: Bool = true
    ) throws -> ChannelMetadataEntity {
        let metadataEntity = try upsertChannelMetadataOnly(metadata)
        if syncChat {
            try syncChannelChat(metadata: metadata, chatting: nil, isHide: nil)
        }
        return metadataEntity
    }

    // MARK: - Private

    /// Persist the full channel data without handling the Chat table.
    @discardableResult
    private func upsertChannelData(_ data: ChannelApiData) throws -> ChannelMetadataEntity {
        let metadata = data.metadata
        let metadataEntity = try upsertChannelMetadataOnly(metadata)

        let memberEntities = normalizeMemberEntities(
            memberList: data.memberList
        )
        if !memberEntities.isEmpty {
            try channelMemberOpr.insert(with: memberEntities, isNotify: true)
        }
        return metadataEntity
    }

    /// Persist the channel metadata snapshot without handling the Chat table.
    @discardableResult
    private func upsertChannelMetadataOnly(_ metadata: ChannelApiMetadata) throws -> ChannelMetadataEntity {
        let dto = ChannelMetadataCommonDTO(
            id: metadata.channelId,
            name: metadata.name,
            avatarURL: metadata.avatarURL,
            notice: metadata.announcement,
            introduction: metadata.description,
            memberCount: metadata.memberCount,
            linkCode: metadata.linkCode,
            publicSearchEnabled: metadata.publicSearchEnabled,
            allMuted: metadata.allMuted,
            disbanded: metadata.disbanded,
            createdAt: metadata.createdAt
        )
        return try channelMetadataOpr.upsert(with: dto)
    }

    /// Handle side effects after a Switchboard metadata update.
    /// The caller must persist the metadata itself first.
    private func handleMetadataUpdated(
        oldMetadata: ChannelMetadataEntity?,
        newMetadata: ChannelApiMetadata
    ) throws {
        let becameDisbanded = newMetadata.disbanded && oldMetadata?.disbanded != true
        if becameDisbanded {
            try handleChannelDisbanded(channelId: newMetadata.channelId)
        }
    }

    /// Local convergence after the channel enters the dissolved state:
    /// 1. Clear local member relations (owner/admin/self)
    /// 2. Force the member count to 0
    private func handleChannelDisbanded(channelId: String) throws {
        try channelMemberOpr.deleteAll(id: channelId, isNotify: true)
        try channelMetadataOpr.updateMemberCount(
            id: channelId,
            memberCount: 0,
            isNotify: true
        )
    }

    private func syncChannelChat(metadata: ChannelApiMetadata, chatting: Bool?, isHide: Bool?) throws {
        try ChatOpr.shared.upsert(
            id: metadata.channelId,
            type: .channel,
            chatting: chatting,
            createdAt: ChannelService.chatCreatedAt(from: metadata.createdAt),
            isNotify: true
        )
        if let isHide {
            try ChatOpr.shared.update(id: metadata.channelId, isHide: isHide, isNotify: true)
        }
        extensionService.updateExtensionChat(key: metadata.channelId, name: metadata.name)
        if chatting != nil || isHide != nil {
            let chatExtAttrSender = SendChatExtAttr(keyPair: userKeyPair)
            chatExtAttrSender.sendEvent(
                recipient: metadata.channelId,
                isHide: isHide,
                chatting: chatting
            )
        }
    }
}
