//
//  ChannelDBCoordinator+Owner.swift
//  MOSS
//

import MossClientDB
import Foundation
import MossKit

/// Channel transfer info, key: channelId
typealias ChannelOwnerTransferData = [String: ChannelOwnerTransferInfo]

struct ChannelOwnerTransferInfo: Codable {
    let applyId: String
    let targetPubkey: String
    /// Request expiration time in ms
    let expiredAt: Int64

    var isExpired: Bool {
        let currentTime = Int64(Date().timeIntervalSince1970 * 1000)
        return currentTime > expiredAt
    }
}

extension SettingsEntityName {
    static var channelOwnerTransferData = registerName("channelOwnerTransferData")
}

extension ChannelDBCoordinator {
    // MARK: - Owner Transfer Cache

    func loadOwnerTransferData() {
        let data: ChannelOwnerTransferData? = SettingsOpr.shared.findByName(name: .channelOwnerTransferData)
        ownerTransferData = data ?? [:]
    }

    func clearOwnerTransferDB() {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.clearOwnerTransferDB()
            }
            return
        }
        ownerTransferData = [:]
        saveOwnerTransferDataToDB()
    }

    func saveOwnerTransferDataToDB() {
        try? SettingsOpr.shared.upsert(name: .channelOwnerTransferData, value: ownerTransferData)
    }

    // MARK: - Owner Transfer WS Sync

    func handleTransferOwner(_ response: ChannelTransferOwnerResponseData) {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.handleTransferOwner(response)
            }
            return
        }

        ChatDLog("handleTransferOwner response: \(response)")
        let channelId = response.channelId

        switch response.status {
        case .pending:
            let newInfo = ChannelOwnerTransferInfo(
                applyId: response.applyId,
                targetPubkey: response.targetPubkey,
                expiredAt: response.expiredAt
            )
            ownerTransferData[channelId] = newInfo
            postChannelMetadataDidUpserted(channelId: channelId)
        case .expired, .accepted, .rejected, .canceled:
            let cached = ownerTransferData[channelId]
            if let cached, cached.applyId == response.applyId {
                ownerTransferData.removeValue(forKey: channelId)
                postChannelMetadataDidUpserted(channelId: channelId)
            }
        }

        saveOwnerTransferDataToDB()
    }

    private func postChannelMetadataDidUpserted(channelId: String) {
        NotificationCenter.default.post(name: .ChannelMetadataEntityDidUpserted, object: channelId)
    }
}
