//
//  ChatNotificationListViewController+Delegate.swift
//  MOSS
//

import MossClientUI
import MossKit
import UIKit

extension ChatNotificationListViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return manager.cellModels.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: ChatNotificationListCell.cellIdentifier,
            for: indexPath
        )
        if let cell = cell as? ChatNotificationListCell {
            cell.cellModel = manager.cellModels.value(of: indexPath.row)
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard indexPath.row < manager.cellModels.count else {
            return
        }
        handleDidSelectNotice(indexPath: indexPath)
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        guard indexPath.row < manager.cellModels.count else {
            return ChatNotificationListCell.cellHeight
        }
        return manager.cellModels[indexPath.row].cachedCellHeight
    }

    func tableView(
        _ tableView: UITableView,
        trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {
        guard indexPath.row < manager.cellModels.count else {
            return nil
        }
        let noticeId = manager.cellModels[indexPath.row].noticeId
        let action = UIContextualAction(style: .destructive, title: "chats_item_slides_delete".localized) { [weak self] _, _, completion in
            guard let self else {
                completion(false)
                return
            }
            handleDeleteNoticeAction(indexPath: indexPath, noticeId: noticeId, completion: completion)
        }
        action.backgroundColor = .error6
        let configuration = UISwipeActionsConfiguration(actions: [action])
        configuration.performsFirstActionWithFullSwipe = false
        return configuration
    }
}
