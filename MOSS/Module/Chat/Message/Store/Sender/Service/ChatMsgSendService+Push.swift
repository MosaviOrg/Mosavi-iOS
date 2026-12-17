//
//  ChatMsgSendService+Push.swift
//  MOSS
//

import MossClientDB
import MossClientRelay
import Foundation
import MossNostrKit
import MossKit

extension ChatMsgSendService: NIP44v2Encrypting {

    func sendPushNotification(originalEvent event: NostrEvent, messageEntity: MessageEntity, chatType: ChatType) {
        let selfUserName = AccountServiceInstance()?.userAccount?.metadata?.userName
        let selfName = selfUserName ?? ""
        let msgType = messageEntity.type

        let content = messageEntity.plaintext
        let _content = content.replacingNewlinesWithSpaces()
        // content for notification push display
        var notificationContent = _content
        switch msgType {
        case .text:
            // only cut text message
            if _content.count > AppSettings.Chat.notificationContentLimit {
                notificationContent = String(_content.prefix(AppSettings.Chat.notificationContentLimit)) + "..."
            }
        case .groupCard:
            if let card = try? content.parse(to: MessageGroupCard.self) {
                notificationContent = card.descText(userName: selfName)
            } else {
                notificationContent = ""
            }
        case .channelCard:
            if let card = try? content.parse(to: MessageChannelCard.self) {
                notificationContent = card.name ?? ""
            } else {
                notificationContent = ""
            }
        default:
            break
        }

        switch chatType {
        case .dm:
            sendDMPush(messageEntity, notificationContent, event)
        case .channel:
            sendChannelPush(messageEntity, notificationContent, event)
        case .group:
            sendGroupPush(messageEntity, notificationContent, event)
        case .team:
            break
        }
    }

    // MARK: - DM

    private func sendDMPush(
        _ messageEntity: MessageEntity,
        _ content: String,
        _ event: NostrEvent
    ) {
        // For the current user, chatId is the message recipient
        let recipient = messageEntity.chatId
        do {
            // Encrypt message content
            let notificationContent = try encrypt(
                plaintext: content,
                privateKeyA: keypair.privateKeyHex,
                publicKeyB: recipient
            )
            PushService.sendDMNotification(
                keyPair: keypair,
                event: event,
                messageEntity: messageEntity,
                content: notificationContent  // encrypted content
            )
        } catch {
            ChatELog("Failed to encrypt DM push content: \(error)")
            return
        }
    }

    // MARK: - Group

    private func sendGroupPush(
        _ messageEntity: MessageEntity,
        _ content: String,
        _ event: NostrEvent
    ) {
        var mentions = [String]()
        if messageEntity.tagExtra?.mentionAll == true {
            mentions.append("All")
        } else {
            mentions = messageEntity.tagExtra?.mentions ?? []
        }

        let selfMemberEntity = GroupMemberOpr.shared.findSelf(groupId: messageEntity.chatId)
        var userName = NostrUtils.shortenPubkey(keypair.publicKeyHex)
        if let alias = selfMemberEntity?.alias, alias.count > 0 {
            userName = alias
        } else if let selfUserName = AccountServiceInstance()?.userAccount?.metadata?.userName {
            userName = String(selfUserName.prefix(32))
        }

        // Build notification content
        do {
            let genPubkey = try GroupHelper.getNewestGenkey(messageEntity.chatId).publicKeyHex
            let notificationContent = try encrypt(
                plaintext: content,
                privateKeyA: keypair.privateKeyHex,
                publicKeyB: genPubkey
            )

            PushService.sendGroupNotification(
                keyPair: keypair,
                event: event,
                userName: userName,
                messageEntity: messageEntity,
                mentions: mentions,
                content: notificationContent  // encrypted content
            )
        } catch {
            ChatELog("Failed to encrypt group push preview: \(error)")
            return
        }
    }

    // MARK: - Channel

    private func sendChannelPush(
        _ messageEntity: MessageEntity,
        _ content: String,
        _ event: NostrEvent
    ) {
        var mentions = [String]()
        if messageEntity.tagExtra?.mentionAll == true {
            mentions.append("All")
        } else {
            mentions = messageEntity.tagExtra?.mentions ?? []
        }

        let selfMemberEntity = ChannelMemberOpr.shared.findSelf(channelId: messageEntity.chatId)
        var userName = NostrUtils.shortenPubkey(keypair.publicKeyHex)
        if let alias = selfMemberEntity?.alias, alias.count > 0 {
            userName = alias
        } else if let selfUserName = AccountServiceInstance()?.userAccount?.metadata?.userName {
            userName = String(selfUserName.prefix(32))
        }

        PushService.sendChannelNotification(
            keyPair: keypair,
            event: event,
            userName: userName,
            messageEntity: messageEntity,
            mentions: mentions,
            content: content
        )
    }
}
