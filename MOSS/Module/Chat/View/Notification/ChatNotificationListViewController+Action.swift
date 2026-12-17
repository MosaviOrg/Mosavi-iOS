//
//  ChatNotificationListViewController+Action.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit

extension ChatNotificationListViewController {
    // MARK: - Click Action

    func handleDidSelectNotice(indexPath: IndexPath) {
        guard indexPath.row < manager.cellModels.count else {
            return
        }
        let latestCellModel = manager.cellModels[indexPath.row]
        switch latestCellModel.noticeType {
        case .ownerTransfer:
            handleTransferNoticeTap(indexPath: indexPath)
        }
    }

    func handleTransferNoticeTap(indexPath: IndexPath) {
        guard let refreshResult = manager.refreshedTransferNoticeModel(at: indexPath) else {
            return
        }
        let latestCellModel = refreshResult.model
        let chatId = latestCellModel.chatId
        if refreshResult.didUpdate {
            tableView.reloadRows(at: [indexPath], with: .none)
        }
        guard ChatOpr.shared.exist(id: chatId) == true else {
            MSAlert.showToast(title: notMemberToastText)
            return
        }
        switch latestCellModel.status {
        case .pending:
            handlePendingTransferNoticeAction(chatId: chatId)
        case .canceled, .accepted, .rejected, .expired:
            enterChat(chatId: chatId)
        }
    }

    func enterChat(chatId: String) {
        let config = PushMessageConfiguration(chatId: chatId)
        ChatServiceInstance()?.pushChatMessage(config: config)
    }

    // MARK: - Top Bar Action

    @objc func clearAction() {
        MSAlert.showAlert(
            title: clearConfirmText,
            rightActionTitle: "universal_ok_button".localized,
            rightHandler: { [weak self] in
                self?.handleClearAction()
            }
        )
    }

    func handleClearAction() {
        Task { @MainActor [weak self] in
            guard let self else { return }
            beginLoading()
            do {
                try await manager.clearAll()
            } catch {
                error.showApiErrorToast()
                ChatELog("ChatNotificationListViewController clearAll failed: \(error)")
            }
            tableView.reloadData()
            updateEmptyState()
            endLoading()
        }
    }

    func handleDeleteNoticeAction(
        indexPath: IndexPath,
        noticeId: String,
        completion: @escaping (Bool) -> Void
    ) {
        Task { @MainActor [weak self] in
            guard let self else {
                completion(false)
                return
            }
            beginLoading()
            let isSuccess: Bool
            do {
                try await manager.deleteNotice(noticeId: noticeId)
                isSuccess = true
            } catch {
                error.showApiErrorToast()
                ChatELog("ChatNotificationListViewController deleteNotice failed, noticeId: \(noticeId), error: \(error)")
                isSuccess = false
            }
            if isSuccess {
                self.tableView.performBatchUpdates {
                    self.tableView.deleteRows(at: [indexPath], with: .automatic)
                }
                updateEmptyState()
            }
            endLoading()
            completion(isSuccess)
        }
    }
}
