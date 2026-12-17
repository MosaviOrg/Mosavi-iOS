//
//  GroupService+Metadata.swift
//  MOSS
//

import MossClientDB
import MossClientRelay
import MossNostrKit

extension GroupService {
    /// Modify group info
    /// - Parameters:
    ///   name: modifying the name also sends a notification message
    ///   notice: an empty string clears the group notice
    @discardableResult
    func updateMetadataInfoV2(
        id: String,
        name: String? = nil,
        avatarURL: URL? = nil,
        notice: String? = nil,
        requestReview: Bool? = nil
    ) async throws -> GroupMetadataEntity? {
        if name == nil && avatarURL == nil && notice == nil && requestReview == nil {
            throw GroupServiceError.invalidInput
        }

        let versionNumber = GroupHelper.groupVersionNumber(for: id)

        // Query the latest genkey
        let genkey = try GroupHelper.getNewestGenkey(id)

        var params = GroupChatUpdateMetadataRequestParams(
            versionNumber: versionNumber,
            metadataEncryptPubkey: genkey.publicKeyHex,
            eventList: []
        )
        /* event list */
        var eventList: [String] = []
        var nostrEvents: [NostrEvent] = []
        var noticePushContext: GroupNoticeEventContext?

        if let name {
            params.name = try GroupTool.encryptPlaintext(name, with: genkey)

            // If the group name was changed, send a notification event
            // kind=1059 #k=3042 msg_type=10
            let renameEvent = try createRenameMsgEvent(
                groupId: id,
                genkey: genkey,
                name: name
            )
            nostrEvents.append(renameEvent)
            if let eventString = renameEvent.toJsonString() {
                eventList.append(eventString)
            }
            params.eventList = eventList
        }

        if let avatarURL {
            params.picture = try GroupTool.encryptPlaintext(avatarURL.absoluteString, with: genkey)
        }
        if let notice {
            params.notice = try GroupTool.encryptPlaintext(notice, with: genkey)
            if let noticeEventContext = try makeNoticeEventContextIfNeeded(
                groupId: id,
                genkey: genkey,
                notice: notice
            ) {
                let noticeEvent = noticeEventContext.event
                nostrEvents.append(noticeEvent)
                noticePushContext = noticeEventContext
                if let eventString = noticeEvent.toJsonString() {
                    eventList.append(eventString)
                }
                params.eventList = eventList
            }
        }

        /* Review settings */
        params.requireReview = requestReview
        // If review is off, the genkey must be encrypted with the client key
        if requestReview == false {
            params.encryptedGenkeyWithClientKey = try generateClientEncryptedGenkey(genkey: genkey)
        }

        let response = try await updateGroupMetadataApi(
            groupId: id,
            params: params
        )

        let updatedMetadataEntity = try dbCoordinator.handleMetadataUpdated(
            groupId: id,
            versionNumber: response.versionNumber,
            metadata: response.metadata
        )

        publishEvents(nostrEvents)
        sendNoticePushIfNeeded(groupId: id, context: noticePushContext)

        return updatedMetadataEntity
    }

    /// Update the group's burn after reading setting
    func updateBARSettings(
        id: String,
        barContent: BurnAfterReadTTLContent,
        barSwitchMsgEvent: NostrEvent
    ) async throws {
        let versionNumber = GroupHelper.groupVersionNumber(for: id)

        // Query the latest genkey
        let genkey = try GroupHelper.getNewestGenkey(id)

        /* event list */
        var eventList: [String] = []
        let nostrEvents: [NostrEvent] = [barSwitchMsgEvent]

        if let eventString = barSwitchMsgEvent.toJsonString() {
            eventList.append(eventString)
        }

        /* API request */
        let params = GroupChatUpdateMetadataRequestParams(
            versionNumber: versionNumber,
            burnAfterRead: barContent,
            metadataEncryptPubkey: genkey.publicKeyHex,
            eventList: eventList
        )
        let response = try await updateGroupMetadataApi(
            groupId: id,
            params: params
        )

        try dbCoordinator.handleMetadataUpdated(
            groupId: id,
            versionNumber: response.versionNumber,
            metadata: response.metadata
        )

        publishEvents(nostrEvents)
    }

    /// When metadata does not need updating,
    /// re-encrypt the metadata with the new genkey
    /// and update the client-key-encrypted genkey (if review is off)
    internal func encryptCurrentMetadata(
        for groupId: String,
        with genkey: KeyPair
    ) throws -> GroupChatMetadataForUpdateGenkey {
        guard let currentMetadataEntity = GroupMetadataOpr.shared.find(id: groupId) else {
            throw GroupServiceError.groupNotFound
        }
        let currentGenkey = try GroupHelper.getNewestGenkey(groupId)

        let encryptedMetadata: [[String]] = try currentMetadataEntity.encryptedMetadata.map { pair in
            guard pair.count >= 2 else {
                return pair
            }
            let valueIndex = 1
            let value = pair[valueIndex]
            // Empty value, return directly
            if value.count <= 0 {
                return pair
            }

            // Decrypt first
            let decryptedValue = try decrypt(payload: value, privateKeyA: currentGenkey.privateKeyHex, publicKeyB: currentGenkey.publicKeyHex)
            let encryptedValue = try GroupTool.encryptPlaintext(decryptedValue, with: genkey)
            var pair = pair
            pair[valueIndex] = encryptedValue
            return pair
        }

        var params = GroupChatMetadataForUpdateGenkey(
            encryptedMetadata: encryptedMetadata,
            metadataEncryptPubkey: genkey.publicKeyHex
        )

        /* If review is off, generate the genkey encrypted with the client key */
        if currentMetadataEntity.requireReview == false {
            let clientEncryptedGenkey = try generateClientEncryptedGenkey(genkey: genkey)
            params.encryptedGenkeyWithClientKey = clientEncryptedGenkey
        }
        return params
    }

    // MARK: - check point for chat ext attr
    /// When newly joining a group
    /// - First upsert the group chat record locally (to ensure the correct type), then send ChatExtAttr with chatting=true
    internal func joinGroupCheckPoint(groupId: String) {
        // First make sure the group chat record exists locally with the correct type, so the group appears in the conversation list even if the network send fails
        try? dbCoordinator.updateChattingState(groupId: groupId, chatting: true)
        Task {
            let chatExtAttrSender = SendChatExtAttr(keyPair: keypair)
            do {
                _ = try await chatExtAttrSender.sendEventAsync(recipient: groupId, chatting: true)
            } catch {
                ChatELog("joinGroupCheckPoint: failed to send ChatExtAttr for group \(groupId): \(error)")
            }
        }
    }
}

private extension GroupService {

    struct GroupNoticeEventContext {
        let event: GiftWrapEvent
        let pushContent: String?
    }

    func makeNoticeEventContextIfNeeded(
        groupId: String,
        genkey: KeyPair,
        notice: String
    ) throws -> GroupNoticeEventContext? {
        guard !notice.isEmpty else {
            return nil
        }
        guard let groupNotice = GroupNotice.decodeNotice(from: notice) else {
            throw GroupServiceError.invalidInput
        }

        let noticePrefix = "[\("message_tag_alarm_group_notice".localized)]\n"
        let plainText = noticePrefix + groupNotice.content
        let sender = SendGroupMessage(keyPair: keypair)
        let event = try sender.generateEvent(
            groupId: groupId,
            genPubkey: genkey.publicKeyHex,
            plaintext: plainText,
            messageType: .text,
            createdAt: groupNotice.createdAt
        )
        let pushContent: String?
        do {
            pushContent = try encrypt(
                plaintext: plainText,
                privateKeyA: keypair.privateKeyHex,
                publicKeyB: genkey.publicKeyHex
            )
        } catch {
            pushContent = nil
            ChatELog("Failed to encrypt group notice push preview: \(error)")
        }
        return GroupNoticeEventContext(event: event, pushContent: pushContent)
    }

    func sendNoticePushIfNeeded(groupId: String, context: GroupNoticeEventContext?) {
        guard let context, let pushContent = context.pushContent else {
            return
        }
        PushService.sendEventNotification(
            keyPair: keypair,
            chatID: groupId,
            chatType: .group,
            msgType: .text,
            event: context.event,
            content: pushContent
        )
    }
}
