//
//  ChatRootViewController+Action.swift
//  MOSS
//

import MossClientUI
import MossKit

extension ChatRootViewController {
    @objc func addButtonAction() {
        let item1 = MossFWMenuItem(
            title: "chats_menu_new_chat".localized,
            icon: .chatPlusNewChat,
            action: {
                GroupService.presentGroupCreate(fromPubkey: nil)
            }
        )
        let item2 = MossFWMenuItem(
            title: "chats_menu_add_contacts".localized,
            icon: .chatPlusAddContacts,
            action: {
                ContactServiceInstance()?.pushContactAdd()
            }
        )
        let item3 = MossFWMenuItem(
            title: "channel_create_channel_menu".localized,
            icon: .chatPlusNewChannel,
            action: {
                ChannelService.presentChannelCreate()
            }
        )
        let item4 = MossFWMenuItem(
            title: "chats_menu_scan_qr".localized,
            icon: .chatPlusScan,
            action: {
                let config = QRCodeScanConfiguration(scene: .chat)
                QRCodeServiceInstance()?.showQRCodeScan(config: config)
            }
        )
        let items = [item1, item2, item3, item4]
        MossFWMenu.shared.showMenu(in: self, items: items)
    }
}
