//
//  GroupChatDBCoordinator+Apply.swift
//  MOSS
//

import MossClientDB
import MossKit

extension SettingsEntityName {
    static var groupApplyInfoData = registerName("groupApplyInfoData")
}

extension GroupChatDBCoordinator {

    func loadApplyInfoDataFromDB() {
        let data: GroupApplyInfoData? = SettingsOpr.shared.findByName(name: .groupApplyInfoData)
        applyInfoData = data ?? [:]
    }

    func clearApplyInfoData() {
        applyInfoData = [:]
    }

    /// Handle join application info; pushed only when there are updates
    func handleApplyInfo(infoData: GroupApplyInfoData) {
        // Update in-memory data
        infoData.forEach { infoDict in
            let groupId = infoDict.key
            let info = infoDict.value
            if info.pendingCount == 0 {
                // Delete the local record
                applyInfoData.removeValue(forKey: groupId)
            } else {
                applyInfoData.updateValue(info, forKey: groupId)
            }
            // Notify the UI to refresh
            NotificationCenter.default.post(name: .GroupMetadataEntityDidUpserted, object: groupId)
        }
        // DB storage
        saveApplyInfoDataToDB()
    }

    /// Handle the join application list; after the app logs in and wss connects, the full list is pulled
    func handleApplyInfoList(infoData: GroupApplyInfoData) {
        // Fully update in-memory data
        applyInfoData = infoData
        // DB storage
        saveApplyInfoDataToDB()
    }

    func saveApplyInfoDataToDB() {
        try? SettingsOpr.shared.upsert(name: .groupApplyInfoData, value: applyInfoData)
    }
}
