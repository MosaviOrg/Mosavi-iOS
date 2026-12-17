//
//  ChannelService+Metadata.swift
//  MOSS
//

import MossClientDB
import MossClientRelay
import Foundation
import MossKit
import MossNostrKit

extension SettingsEntityName {
    /// Last sync timestamp of the my-channels list
    static var sinceOfMyChannelList = registerName("sinceOfMyChannelList")
}

extension ChannelService {
    var userName: String {
        return userMetadata?.userName ?? NostrUtils.shortenPubkey(keypair.publicKeyHex)
    }

    /// Create channel
    func createChannel(
        name: String,
        avatarURL: URL?,
        introduction: String?
    ) async throws -> ChannelMetadataEntity {
        let channelName = name.trimmed
        guard !channelName.isEmpty else {
            throw ChannelServiceError.invalidInput
        }
        let params = ChannelCreateRequestParams(
            metadata: .init(
                name: channelName,
                description: introduction,
                avatar: avatarURL
            )
        )
        let response = try await apiService.createChannel(params: params)
        let metadataEntity = try dbCoordinator.upsertChannelDataAndChat(response, activateChat: true)
        try? SettingsOpr.shared.upsert(name: .hasCreatedChannel, value: true)
        return metadataEntity
    }

    /// Update channel metadata
    func updateChannelMetadata(
        id: String,
        name: String,
        avatarURL: URL?,
        introduction: String?
    ) async throws -> ChannelMetadataEntity {
        guard ChannelMetadataOpr.shared.find(id: id) != nil else {
            throw ChannelServiceError.channelNotFound
        }

        let channelName = name.trimmed
        guard !channelName.isEmpty else {
            throw ChannelServiceError.invalidInput
        }
        let params = ChannelUpdateRequestParams(
            name: channelName,
            description: introduction,
            avatar: avatarURL
        )
        let response = try await apiService.updateChannel(channelId: id, params: params)
        return try dbCoordinator.upsertChannelDataAndChat(response)
    }

    /// Update channel announcement
    @discardableResult
    func updateChannelNotice(
        id: String,
        notice: String?
    ) async throws -> ChannelMetadataEntity {
        guard ChannelMetadataOpr.shared.find(id: id) != nil else {
            throw ChannelServiceError.channelNotFound
        }
        let announcementEventContext = try makeAnnouncementEventContext(channelId: id, notice: notice)
        let params = ChannelUpdateRequestParams(
            announcement: notice,
            eventList: announcementEventContext.map { [$0.event] }
        )
        let response = try await apiService.updateChannel(channelId: id, params: params)
        let entity = try dbCoordinator.upsertChannelDataAndChat(response)
        sendAnnouncementPushIfNeeded(channelId: id, context: announcementEventContext)
        return entity
    }
}

private extension ChannelService {

    struct ChannelAnnouncementEventContext {
        let event: NostrEvent
        let pushContent: String
    }

    func makeAnnouncementEventContext(
        channelId: String,
        notice: String?
    ) throws -> ChannelAnnouncementEventContext? {
        guard let notice, !notice.isEmpty else {
            return nil
        }
        guard let announcement = GroupNotice.decodeNotice(from: notice) else {
            throw ChannelServiceError.invalidInput
        }

        let noticePrefix = "[\("channel_profile_announcement_entry_label".localized)]\n"
        let content = noticePrefix + announcement.content
        let sender = SendChannelMessage(keyPair: keypair)
        let event = try sender.generateEvent(
            channelId: channelId,
            content: content,
            messageType: .text,
            createdAt: announcement.createdAt
        )
        return ChannelAnnouncementEventContext(event: event, pushContent: content)
    }

    func sendAnnouncementPushIfNeeded(channelId: String, context: ChannelAnnouncementEventContext?) {
        guard let context else {
            return
        }
        PushService.sendEventNotification(
            keyPair: keypair,
            chatID: channelId,
            chatType: .channel,
            msgType: .text,
            event: context.event,
            content: context.pushContent
        )
    }
}

extension ChannelService {
    static func chatCreatedAt(from timestamp: Int64) -> Int64 {
        // The Chat table uses second-level timestamps, while the channel API has historically returned either seconds or milliseconds.
        return timestamp > 1_000_000_000_000 ? timestamp / 1000 : timestamp
    }
}
