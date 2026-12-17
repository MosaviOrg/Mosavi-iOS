//
//  ChannelNotificationListViewController.swift
//  MOSS
//

import MossClientUI
import MossKit

final class ChannelNotificationListViewController: ChatNotificationListViewController {
    private let channelNotificationManager = ChatNotificationListManager(scene: .channel)

    override func viewDidLoad() {
        super.viewDidLoad()
        addObservers()
    }

    override var manager: ChatNotificationListManager {
        return channelNotificationManager
    }

    override var pageTitle: String {
        return "contacts_tab_channel_notices_menu".localized
    }

    override var clearConfirmText: String {
        return "contacts_tab_channel_notices_clear_all_confirm_popup_content".localized
    }

    override var notMemberToastText: String {
        return "universal_channel_chat_not_member_toast".localized
    }

    override func handlePendingTransferNoticeAction(chatId: String) {
        let changeOwnerVC = ChannelChangeOwnerViewController(channelId: chatId)
        navigationController?.pushViewController(changeOwnerVC, animated: true)
    }

    // MARK: - Observer

    private func addObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(channelMetadataEntityDidUpserted(_:)),
            name: .ChannelMetadataEntityDidUpserted,
            object: nil
        )
    }

    @objc private func channelMetadataEntityDidUpserted(_ notification: Notification) {
        DispatchQueue.asyncMain { [weak self] in
            self?.reloadData()
        }
    }
}
