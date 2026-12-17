//
//  ChatContactCardViewController+Action.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import Foundation
import SnapKit
import MossKit

extension ChatContactCardViewController {

    func handleContactSelect(pubkey: String) {
        switch config.enterFrom {
        case .contactCard, .groupShare:
            presentContactAlert(contactPubkey: pubkey)
        case .forward:
            break
        }
    }

    func presentContactAlert(contactPubkey: String) {
        guard let chatId = config.chatId,
              let chatEntity = ChatOpr.shared.find(id: chatId),
              let contactChatEntity = ChatOpr.shared.find(id: contactPubkey) else {
            return
        }
        let sendView: ContactCardSendView
        if config.enterFrom == .contactCard {
            sendView = ContactCardSendView(chatEntity: chatEntity, cardChatEntity: contactChatEntity)
        } else {
            sendView = ContactCardSendView(chatEntity: contactChatEntity, cardChatEntity: chatEntity)
        }
        sendView.show(in: self.view)
        sendView.confirmBlock = { [weak self] text in
            self?.dismiss(animated: true, completion: { [weak self] in
                self?.config.confirmBlock?(contactPubkey, text)
            })
        }
    }
}
