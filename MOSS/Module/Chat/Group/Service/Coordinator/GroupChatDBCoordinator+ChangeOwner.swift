//
//  GroupChatDBCoordinator+ChangeOwner.swift
//  MOSS
//

import MossClientDB
import MossKit

/// Group owner transfer info, key: groupId
typealias GroupChangeOwnerData = [String: GroupChangeOwnerInfo]
struct GroupChangeOwnerInfo: Codable {
    let applyId: String
    let targetPubkey: String
    /// Application expiration time in ms
    let expiredAt: Int64

    var isExpired: Bool {
        let currentTime = Int64(Date().timeIntervalSince1970 * 1000)
        return currentTime > expiredAt
    }
}

extension SettingsEntityName {
    static var groupChangeOwnerData = registerName("groupChangeOwnerData")
}

extension GroupChatDBCoordinator {

    func loadChangeOwnerData() {
        let data: GroupChangeOwnerData? = SettingsOpr.shared.findByName(name: .groupChangeOwnerData)
        changeOwnerData = data ?? [:]
    }

    func clearChangeOwnerData() {
        changeOwnerData = [:]
    }

    func clearChangeOwnerDB() {
        changeOwnerData = [:]
        saveChangeOwnerDataToDB()
    }

    func saveChangeOwnerDataToDB() {
        try? SettingsOpr.shared.upsert(name: .groupChangeOwnerData, value: changeOwnerData)
    }

    func handleApplyChangeOwner(responses: [GroupChatApplyChangeOwnerResponse]) {
        for response in responses {
            ChatDLog("handleApplyChangeOwner response: \(response)")
            let groupId = response.groupId
            switch response.status {
            case .pending:
                let newInfo = GroupChangeOwnerInfo(applyId: response.applyId, targetPubkey: response.targetPubkey, expiredAt: response.expiredAt)
                changeOwnerData[groupId] = newInfo
                postGroupMetadataEntityDidUpserted(groupId: groupId)
            case .expired, .accepted, .rejected, .canceled:
                let findInfo = changeOwnerData[groupId]
                if let findInfo, findInfo.applyId == response.applyId {
                    // applyId matches, delete the data
                    changeOwnerData.removeValue(forKey: groupId)
                    postGroupMetadataEntityDidUpserted(groupId: groupId)
                }
            }
        }
        saveChangeOwnerDataToDB()
    }

    func removeApplyChangeOwnerInfo(groupId: String, applyId: String) {
        ChatDLog("removeApplyChangeOwnerInfo groupId: \(groupId), applyId: \(applyId)")
        let findInfo = changeOwnerData[groupId]
        if let findInfo, findInfo.applyId == applyId {
            // applyId matches, delete the data
            changeOwnerData.removeValue(forKey: groupId)
            postGroupMetadataEntityDidUpserted(groupId: groupId)
        }
        saveChangeOwnerDataToDB()
    }

    private func postGroupMetadataEntityDidUpserted(groupId: String) {
        NotificationCenter.default.post(name: .GroupMetadataEntityDidUpserted, object: groupId)
    }
}
