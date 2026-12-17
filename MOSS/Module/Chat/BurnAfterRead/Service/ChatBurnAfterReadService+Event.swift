//
//  ChatBurnAfterReadService+Event.swift
//  MOSS
//

import MossClientDB
import MossClientRelay
import MossNostrKit

extension ChatBurnAfterReadService: NIP44v2Encrypting {

    /// Enables or modifies burn-after-reading settings
    func openBurnAfterRead(id: String, chatType: ChatType, ttlContent: BurnAfterReadTTLContent) async throws {
        let msgEvent = try await sendBAREvent(chatID: id, chatType: chatType, isOn: true, ttlContent: ttlContent)
        try? await updateBARSettings(chatID: id, chatType: chatType, ttl: ttlContent.ttl)
        try? sendBARNotification(chatID: id, chatType: chatType, isOn: true, event: msgEvent)
    }

    /// Disables burn-after-reading settings
    func closeBurnAfterRead(id: String, chatType: ChatType) async throws {
        let ttlContent = BurnAfterReadTTLContent(type: .custom, ttl: 0)
        let msgEvent = try await sendBAREvent(chatID: id, chatType: chatType, isOn: false, ttlContent: ttlContent)
        try? await updateBARSettings(chatID: id, chatType: chatType, ttl: 0)
        try? sendBARNotification(chatID: id, chatType: chatType, isOn: false, event: msgEvent)
    }

    // MARK: - Private

    private func updateBARSettings(
        chatID: String,
        chatType: ChatType,
        ttl: Int
    ) async throws {
        switch chatType {
        case .dm:
            try? await apiService.updateBARSettings(pubkeyA: keyPair.publicKeyHex, pubkeyB: chatID, ttl: ttl)
        case .team, .group, .channel:
            throw ChatBARError.invalidChat
        }
    }

    private func sendBARNotification(
        chatID: String,
        chatType: ChatType,
        isOn: Bool,
        event: NostrEvent
    ) throws {
        // Encrypt message content
        let plaintext = switchPlainText(isOn: isOn)
        let notificationContent: String
        switch chatType {
        case .dm:
            notificationContent = try encrypt(
                plaintext: plaintext,
                privateKeyA: keyPair.privateKeyHex,
                publicKeyB: chatID
            )
        case .group:
            let genPubkey = try GroupHelper.getNewestGenkey(chatID).publicKeyHex
            notificationContent = try encrypt(
                plaintext: plaintext,
                privateKeyA: keyPair.privateKeyHex,
                publicKeyB: genPubkey
            )
        case .team, .channel:
            throw ChatBARError.invalidChat
        }

        PushService.sendEventNotification(
            keyPair: keyPair,
            chatID: chatID,
            chatType: chatType,
            msgType: .text,
            event: event,
            eventKind: .burnAfterReadTTL,
            content: notificationContent
        )
    }

    /// For DMs, sends a nostr event to set the burn-after-reading TTL
    /// For groups, calls the groupService API to set the burn-after-reading TTL
    private func sendBAREvent(
        chatID: String,
        chatType: ChatType,
        isOn: Bool,
        ttlContent: BurnAfterReadTTLContent
    ) async throws -> NostrEvent {
        switch chatType {
        case .dm:
            return try await sendBAREventForDM(chatID: chatID, isOn: isOn, ttlContent: ttlContent)
        case .group:
            // Burn-after-reading toggle notification message
            let msgEvent = try generateDisappearingSwitchEvent(groupID: chatID, isOn: isOn, ttl: ttlContent.ttl)
            try await groupService?.updateBARSettings(id: chatID, barContent: ttlContent, barSwitchMsgEvent: msgEvent)
            return msgEvent
        case .team, .channel:
            throw ChatBARError.invalidChat
        }
    }

    /// Sends the DM burn-after-reading setting event
    private func sendBAREventForDM(
        chatID: String,
        isOn: Bool,
        ttlContent: BurnAfterReadTTLContent
    ) async throws -> NostrEvent {
        // Burn-after-reading setting event
        let ttlSender = SendBurnAfterReadTTL(keyPair: keyPair)
        let ttlEvent = try ttlSender.generateEvent(content: ttlContent, id: chatID, type: .dm)
        // Burn-after-reading toggle notification message
        let msgEvent = try generateDisappearingSwitchEvent(recipient: chatID, isOn: isOn, ttl: ttlContent.ttl)
        // Send the event
        let sender = SendEvents(keyPair: keyPair)
        try await sender.sendEventsAsync(events: [ttlEvent, msgEvent])
        return msgEvent
    }

    /// Group notification message after burn-after-reading is turned on or off
    private func generateDisappearingSwitchEvent(
        groupID: String,
        isOn: Bool,
        ttl: Int
    ) throws -> GiftWrapEvent {
        let plaintext = switchPlainText(isOn: isOn)
        let tags = switchEventTags(isOn: isOn, ttl: ttl)
        let genkey = try GroupHelper.getNewestGenkey(groupID)

        let sendGroupMessage = SendGroupMessage(keyPair: keyPair)
        let rumor = try sendGroupMessage.CreateGroupMessageRumor(
            groupId: groupID,
            content: plaintext,
            genPubkey: genkey.publicKeyHex,
            tags: tags,
            createdAt: Int64(AppDelegate.currentTimestamp),
            signedBy: keyPair
        )
        let event = try sendGroupMessage.CreateGiftWrap(
            withRumor: rumor,
            toRecipient: rumor.genPubkey,
            k: rumor.kind,
            signedBy: keyPair
        )
        return event
    }

    /// DM notification message after burn-after-reading is turned on or off
    private func generateDisappearingSwitchEvent(
        recipient: String,
        isOn: Bool,
        ttl: Int
    ) throws -> MessageEventOfDM {
        let plaintext = switchPlainText(isOn: isOn)
        let tags = switchEventTags(isOn: isOn, ttl: ttl)

        let msgSender = SendDirectMessage(keyPair: keyPair)
        let event = try msgSender.CreateDirectMessage(
            withContent: plaintext,
            toRecipient: recipient,
            tags: tags,
            createdAt: Int64(AppDelegate.currentTimestamp),
            signedBy: keyPair
        )
        return event
    }

    private func switchPlainText(isOn: Bool) -> String {
        let user = AccountServiceInstance()?.userAccount
        let myUserName = user?.metadata?.userName ?? ""
        if isOn {
            return String(format: "chat_disappear_msg_chat_page_old_version_enable_tip".localized, myUserName)
        } else {
            return String(format: "chat_disappear_msg_chat_page_old_version_disable_tip".localized, myUserName)
        }
    }

    /// Adds the message type tag
    private func switchEventTags(isOn: Bool, ttl: Int) -> [Tag] {
        var tags: [Tag] = []
        let disappearingTagValue: DisappearingTagValue = isOn ? .open : .close
        let ttl = isOn ? String(ttl) : "0"
        tags.append(Tag.messageType(MessageType.text.rawValue))
        tags.append(Tag(name: .disappearing, value: disappearingTagValue.rawValue, otherParameters: [ttl]))
        return tags
    }
}
