//
//  ContactConfirmViewController+Action.swift
//  MOSS
//

import MossClientUI
import MossClientCore
import Foundation
import MossClientRelay
import MossKit
import MossNostrKit

extension ContactConfirmViewController {
    @objc func confirmButtonAction() {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return
        }
        let loadingView = MSAlert.loadingToast(from: self)
        loadingView.presentAlert()
        Task { [weak self] in
            guard let self else { return }
            let result = await sendContactApply(keyPair: keyPair)
            // Update APP-Extension share data
            let name = userEntity?.userName
            let alias = aliasTextField?.text?.trimmed
            extensionService.updateExtensionChat(key: pubkey, name: name, alias: alias)
            // Delay because event handler is async operation
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
                loadingView.dismissAlert()
                if result {
                    self?.dismiss(animated: true)
                } else {
                    MSAlert.showNetworkErrorToast()
                }
            }
        }
    }

    private func sendContactApply(keyPair: KeyPair) async -> Bool {
        let result = try? await ContactService.sendRelationship(
            recipient: pubkey,
            operation: .updateState(.ok, text: nil),
            keyPair: keyPair
        )
        if let result {
            MSLogger.info("Contact Confirm success: \(result)", category: .contact)
            return await sendChatExtAttr(keyPair: keyPair)
        } else {
            return false
        }
    }

    private func sendChatExtAttr(keyPair: KeyPair) async -> Bool {
        let chatExtAttr = SendChatExtAttr(keyPair: keyPair)
        let alias = isEmptyString(aliasTextField?.text) ? "" : aliasTextField?.text
        // Accept the friend request; set chatting to true
        let result = try? await chatExtAttr.sendEventAsync(recipient: pubkey, alias: alias, chatting: true)
        if let result {
            MSLogger.info("Contact confirm extAttr success: \(result)", category: .contact)
        }
        return result != nil
    }
}
