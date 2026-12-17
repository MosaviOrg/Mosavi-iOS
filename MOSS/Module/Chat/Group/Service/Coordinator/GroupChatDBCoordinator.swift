//
//  GroupChatDBCoordinator.swift
//  MOSS
//

import MossClientDB
import MossNostrKit

/// Responsible for group-related database coordination
/// All data from group-related APIs and subscriptions is persisted through this class
final class GroupChatDBCoordinator {
    let userKeyPair: KeyPair
    var applyInfoData: GroupApplyInfoData = [:]
    var changeOwnerData: GroupChangeOwnerData = [:]
    var notificationInfo: GroupNotificationInfo?

    init(keyPair: KeyPair) {
        self.userKeyPair = keyPair
        loadApplyInfoDataFromDB()
        loadChangeOwnerData()
        loadNotficationInfo()
    }

    var groupMetadataOpr: GroupMetadataOpr {
        return GroupMetadataOpr.shared
    }

    var groupMemberOpr: GroupMemberOpr {
        return GroupMemberOpr.shared
    }

    func handleWebSocketConnected() {
        // After wss connects, the server pushes all owner transfer data once, so clear the local data first
        clearChangeOwnerDB()
    }

    static func logError(_ string: String) {
        ChatELog("<<GroupChatDBCoordinator>> Error: \(string)")
    }

    static func logInfo(_ string: String) {
        ChatILog("<<GroupChatDBCoordinator>> Info: \(string)")
    }
}
