//
//  GroupChatSubscriber.swift
//  MOSS
//

import Combine
import MossClientNet
import MossNostrKit

class GroupChatSubscriber {
    let userKeyPair: KeyPair
    let dbCoordinator: GroupChatDBCoordinator
    var cancellables = Set<AnyCancellable>()

    var pubkeyB: String? {
        return BotPubkeyCache.shared.getPubkey()
    }

    init(keyPair: KeyPair, dbCoordinator: GroupChatDBCoordinator) {
        self.userKeyPair = keyPair
        self.dbCoordinator = dbCoordinator
        subscribe()
    }

    deinit {
        cancellables.forEach { $0.cancel() }
    }

    private func subscribe() {
        GatewayWebSocketPublisher.shared.groupChatPublisher.sink { [weak self] response in
            guard let self else { return }
            // Handle group chat notifications here
            if response.isEncrypted == false {
                do {
                    let data: GroupChatCommonActionData = try response.parseData()
                    self.handleResponse(data)
                } catch {
                    let str = response.toString() ?? "nil"
                    Self.logError("Failed to parse group chat action data: \(str), error: \(error)")
                }
            } else if let pubkeyB = self.pubkeyB {
                // Decrypt
                do {
                    let data: GroupChatCommonActionData = try response.decryptData(privateKeyA: self.userKeyPair.privateKeyHex, publicKeyB: pubkeyB)
                    self.handleResponse(data)
                } catch {
                    let str = response.toString() ?? "nil"
                    Self.logError("Failed to decrypt group chat action data: \(str), error: \(error)")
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

    private func handleResponse(_ data: GroupChatCommonActionData) {
        Self.logDebug("Received group chat data: \(data)")
        let action = data.action
        // Handle the parsed group chat action data
        do {
            switch data {
            case .create(let data):
                try groupService?.handleCreateGroup(data)
            case .updateMetadata(let data):
                try dbCoordinator.handleMetadataUpdated(groupId: data.groupId, versionNumber: data.versionNumber, metadata: data.metadata)
            case .genkeyUpdate(let data):
                try groupService?.handleGenkeyMetadataUpdated(groupId: data.groupId, versionNumber: data.versionNumber, encryptedGenkey: data.genkey, owner: data.owner, metadata: data.metadata)
            case .updateAlias(let data):
                handleMemberCommonData(data, action: action)
            case .disbandGroup(let data):
                try dbCoordinator.handleDisbandGroup(data)
            case .addMember(let data), .removeMember(let data), .acceptJoinRequest(let data), .memberInviteNoReview(let data), .memberJoin(let data), .memberQuit(let data):
                handleMemberCommonData(data, action: action)
            case .addAdmin(let data):
                try dbCoordinator.handleAdminUpdated(groupId: data.groupId, versionNumber: data.versionNumber, addedAdminList: data.adminList)
            case .removeAdmin(let data):
                try dbCoordinator.handleAdminUpdated(groupId: data.groupId, versionNumber: data.versionNumber, removedAdminList: data.adminList)
            case .applyOwner(let data):
                dbCoordinator.handleApplyChangeOwner(responses: data)
            case .changeOwner(let data):
                handleMemberCommonData(data, action: action)
            case .updateApplyInfo(let infoData):
                dbCoordinator.handleApplyInfo(infoData: infoData)
            case .updateApplyInfoList(let infoData):
                dbCoordinator.handleApplyInfoList(infoData: infoData)
            case .groupNotification(let info):
                dbCoordinator.updateNotificationInfo(info)
            }
        } catch {
            Self.logError("Failed to handle group chat action data: \(action) with error: \(error)")
        }
    }

    /// Common member data handling
    func handleMemberCommonData(_ data: GroupChatMemberCommonResponseData, action: String) {
        Task {
            // Errors in an independent Task are not propagated to the outer catch; the notification action keeps recording failures inside the task.
            do {
                try await groupService?.handleMemberCommonData(data)
            } catch {
                Self.logError("Failed to handle group chat action data: \(action) with error: \(error)")
            }
        }
    }

    static func logError(_ string: String) {
        ChatELog("<<GroupChatSubscriber>> Error: \(string)")
    }

    static func logInfo(_ string: String) {
        ChatILog("<<GroupChatSubscriber>> Info: \(string)")
    }

    static func logDebug(_ string: String) {
        ChatDLog("<<GroupChatSubscriber>> Debug: \(string)")
    }
}
