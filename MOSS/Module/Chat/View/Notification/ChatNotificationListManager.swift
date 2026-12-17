//
//  ChatNotificationListManager.swift
//  MOSS
//

import MossClientNet

final class ChatNotificationListManager {
    enum Scene {
        case group
        case channel
    }

    var apiService: MossApiService?
    private(set) var cellModels = [ChatNotificationCellModel]()

    private let scene: Scene

    init(scene: Scene) {
        self.scene = scene
        if let keyPair = AccountServiceInstance()?.keyPair {
            apiService = MossApiService(keyPair: keyPair)
        }
    }

    func reload() async {
        cellModels.removeAll()
        do {
            switch scene {
            case .group:
                if let response = try await apiService?.groupNoticeList() {
                    cellModels = response.notices.map { ChatNotificationCellModel(notice: $0) }
                }
            case .channel:
                if let response = try await apiService?.channelNoticeList() {
                    cellModels = response.notices.map { ChatNotificationCellModel(notice: $0) }
                }
            }
        } catch {
            ChatELog("ChatNotificationListManager reload failed, scene: \(scene), error: \(error)")
            // Keep current UI data when request failed.
        }
    }

    func clearAll() async throws {
        switch scene {
        case .group:
            _ = try await apiService?.deleteAllGroupNotices()
        case .channel:
            _ = try await apiService?.deleteAllChannelNotices()
        }
        cellModels.removeAll()
    }

    func deleteNotice(noticeId: String) async throws {
        switch scene {
        case .group:
            _ = try await apiService?.deleteGroupNotice(noticeId: noticeId)
        case .channel:
            _ = try await apiService?.deleteChannelNotice(noticeId: noticeId)
        }
        cellModels.removeAll { $0.noticeId == noticeId }
    }

    func refreshedTransferNoticeModel(at indexPath: IndexPath) -> (model: ChatNotificationCellModel, didUpdate: Bool)? {
        guard indexPath.row < cellModels.count else {
            return nil
        }
        var latestCellModel = cellModels[indexPath.row]
        guard latestCellModel.status == .pending, latestCellModel.expiredAt <= Date() else {
            return (latestCellModel, false)
        }
        latestCellModel.status = .expired
        latestCellModel.updateCachedCellHeight(containerWidth: UIScreen.main.bounds.width)
        cellModels[indexPath.row] = latestCellModel
        return (latestCellModel, true)
    }
}
