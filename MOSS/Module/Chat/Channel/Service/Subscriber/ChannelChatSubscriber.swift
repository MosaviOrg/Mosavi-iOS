//
//  ChannelChatSubscriber.swift
//  MOSS
//

import Combine
import Foundation
import MossClientNet
import MossNostrKit

class ChannelChatSubscriber {
    let userKeyPair: KeyPair
    let dbCoordinator: ChannelDBCoordinator
    var cancellables = Set<AnyCancellable>()

    var pubkeyB: String? {
        BotPubkeyCache.shared.getPubkey()
    }

    init(keyPair: KeyPair, dbCoordinator: ChannelDBCoordinator) {
        self.userKeyPair = keyPair
        self.dbCoordinator = dbCoordinator
        subscribe()
    }

    deinit {
        cancellables.forEach { $0.cancel() }
    }

    private func subscribe() {
        GatewayWebSocketPublisher.shared.channelChatPublisher.sink { [weak self] response in
            guard let self else { return }
            if response.isEncrypted == false {
                do {
                    let data: ChannelChatCommonActionData = try response.parseData()
                    self.handleResponse(data)
                } catch {
                    let str = response.toString() ?? "nil"
                    Self.logError("Failed to parse channel chat action data: \(str), error: \(error)")
                }
            } else if let pubkeyB = self.pubkeyB {
                do {
                    let data: ChannelChatCommonActionData = try response.decryptData(
                        privateKeyA: self.userKeyPair.privateKeyHex,
                        publicKeyB: pubkeyB
                    )
                    self.handleResponse(data)
                } catch {
                    let str = response.toString() ?? "nil"
                    Self.logError("Failed to decrypt channel chat action data: \(str), error: \(error)")
                }
            }
        }.store(in: &cancellables)

        if let connectionStatePublisher = GatewayEnvironment.current?.connectionStatePublisher {
            connectionStatePublisher
                .removeDuplicates()
                .sink { [weak self] status in
                    self?.handleConnectionStatus(status)
                }
                .store(in: &cancellables)
        }
    }

    private func handleConnectionStatus(_ status: GatewayWebSocketState) {
        switch status {
        case .connected:
            Self.logInfo("WebSocket status changed: connected")
            dbCoordinator.handleWebSocketConnected()
        case .connecting:
            Self.logDebug("WebSocket status changed: connecting")
        case .notConnected:
            Self.logDebug("WebSocket status changed: notConnected")
        case .unavailable:
            Self.logDebug("WebSocket status changed: unavailable")
        case .error(let error):
            Self.logError("WebSocket status changed: error(\(error))")
        }
    }

    private func handleResponse(_ data: ChannelChatCommonActionData) {
        Self.logDebug("Received channel chat data: \(data)")
        do {
            switch data {
            case .createChannel(let payload), .addMember(let payload):
                try dbCoordinator.upsertChannelDataAndChat(payload, activateChat: true)
                let channelId = payload.metadata.channelId
                Task { [weak self] in
                    await self?.fetchHistoryMessages(channelId: channelId)
                }
            case .memberJoin(let payload):
                try dbCoordinator.upsertChannelDataAndChat(payload, activateChat: true)
                let channelId = payload.metadata.channelId
                if let currentMember = payload.memberList.first(where: { $0.pubkey == userKeyPair.publicKeyHex }),
                   currentMember.isHidden == true {
                    try dbCoordinator.appendAnonymousJoinNotification(
                        channelId: channelId,
                        updatedAt: currentMember.updatedAt
                    )
                }
                Task { [weak self] in
                    await self?.fetchHistoryMessages(channelId: channelId)
                }
            case .updateMetadata(let payload):
                try dbCoordinator.handleMetadataAction(
                    payload.metadata,
                    memberList: payload.memberList
                )
            case .updateMember(let payload):
                try dbCoordinator.upsertMemberList(payload.memberList)
            case .removeMember(let payload):
                try dbCoordinator.applyChannelSessionRemoved(
                    channelId: payload.channelId,
                    pubkey: userKeyPair.publicKeyHex
                )
                try dbCoordinator.appendMemberRemovedSelfNotification(
                    channelId: payload.channelId,
                    updatedAt: payload.member.updatedAt
                )
            case .memberQuit(let payload):
                try dbCoordinator.applyChannelSessionRemoved(
                    channelId: payload.channelId,
                    pubkey: userKeyPair.publicKeyHex
                )
                try dbCoordinator.appendMemberLeftNotification(
                    channelId: payload.channelId,
                    updatedAt: payload.member.updatedAt
                )
            case .addBlock(let payload):
                try dbCoordinator.handleChannelBlocked(channelId: payload.channelId)
            case .transferOwner(let payload):
                dbCoordinator.handleTransferOwner(payload)
            case .channelNotification(let info):
                dbCoordinator.updateNotificationInfo(info)
            case .unknown(let action):
                Self.logInfo("Received unknown channel action: \(action)")
            }
        } catch {
            Self.logError("Failed to handle channel chat action data: \(data.action), error: \(error)")
        }
    }

    static func logError(_ string: String) {
        ChatELog("<<ChannelChatSubscriber>> Error: \(string)")
    }

    static func logInfo(_ string: String) {
        ChatILog("<<ChannelChatSubscriber>> Info: \(string)")
    }

    static func logDebug(_ string: String) {
        ChatDLog("<<ChannelChatSubscriber>> Debug: \(string)")
    }
}
