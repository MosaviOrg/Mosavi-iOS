//
//  GroupNotificationListViewController.swift
//  MOSS
//

import MossClientUI
import MossKit

class GroupNotificationListViewController: ChatNotificationListViewController {

    private let groupNotificationManager = ChatNotificationListManager(scene: .group)

    override func viewDidLoad() {
        super.viewDidLoad()
        addObservers()
    }

    override var manager: ChatNotificationListManager {
        return groupNotificationManager
    }

    override var pageTitle: String {
        return "contacts_tab_group_notices_menu".localized
    }

    override var clearConfirmText: String {
        return "contacts_tab_group_notices_clear_all_confirm_popup_content".localized
    }

    override var notMemberToastText: String {
        return "universal_group_chat_not_member_toast".localized
    }

    override func handlePendingTransferNoticeAction(chatId: String) {
        let changeOwnerVC = GroupChangeOwnerViewController(groupId: chatId)
        navigationController?.pushViewController(changeOwnerVC, animated: true)
    }

    // MARK: - Observer

    private func addObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(groupMetadataEntityDidUpserted(_:)),
            name: .GroupMetadataEntityDidUpserted,
            object: nil
        )
    }

    @objc private func groupMetadataEntityDidUpserted(_ notification: Notification) {
        DispatchQueue.asyncMain { [weak self] in
            self?.reloadData()
        }
    }
}
