//
//  ContactSendRequestViewController+Action.swift
//  MOSS
//

import MossClientUI
import MossClientCore
import MossClientDB
import MossClientRelay
import Foundation
import MossKit
import MossNostrKit

extension ContactSendRequestViewController {
    @objc func sendButtonAction() {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return
        }
        // Check the block relationship between the two and show an alert
        let frontPubkey = pubkey
        let relationship = ContactRelationshipOpr.shared.getRelationship(with: frontPubkey)
        if relationship.contains(.blockedFromMe) {
            MSAlert.showAlert(title: "user_profile_add_blocked_desc".localized)
            return
        } else if relationship.contains(.blockedFromOther) {
            MSAlert.showAlert(title: "send_request_blocked_desc".localized)
            return
        } else if relationship.contains(.inMyContact) {
            MSAlert.showToast(title: "chat_single_content_block_add_friend_popup".localized)
            return
        }

        let loadingView = MSAlert.loadingToast(from: self)
        loadingView.presentAlert()
        Task { [weak self] in
            guard let self else { return }
            let result = await sendContactApply(keyPair: keyPair)
            // Delay because event handler is async operation
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
                loadingView.dismissAlert()
                guard let self else { return }
                if result {
                    // Update APP-Extension share data
                    updateExtensionChat()
                    // Send request notification
                    PushService.sendRequestNotification(keyPair: keyPair, pubkey: pubkey)
                    navigationController?.popViewController(animated: true)
                } else {
                    MSAlert.showNetworkErrorToast()
                }
            }
        }
    }

    private func sendContactApply(keyPair: KeyPair) async -> Bool {
        let text = contentTextView.text.trimmed
        let result = try? await ContactService.sendRelationship(
            recipient: pubkey,
            operation: .updateState(.apply, text: text),
            keyPair: keyPair
        )
        if let result {
            MSLogger.info("Contact send request success: \(result)", category: .contact)
            let sendGreetDMResult = await sendGreetDM(keyPair: keyPair)
            if sendGreetDMResult {
                return await sendChatExtAttr(keyPair: keyPair)
            } else {
                return false
            }
        } else {
            return false
        }
    }

    /// After the friend request is sent successfully, sends the text as a greeting message
    private func sendGreetDM(keyPair: KeyPair) async -> Bool {
        let msgSender = SendDirectMessage(keyPair: keyPair)
        let result = try? await msgSender.sendEventAsync(recipient: pubkey, plaintext: contentTextView.text, messageType: .text, greetings: true)
        if let result {
            MSLogger.info("Contact send greet DM success: \(result)", category: .contact)
        }
        return result?.success == true
    }

    private func sendChatExtAttr(keyPair: KeyPair) async -> Bool {
        let extAttr = SendChatExtAttr(keyPair: keyPair)
        let alias = isEmptyString(aliasTextField.text) ? "" : aliasTextField.text
        // Send the request and set chatting to true; since the other party is not in the contact list yet, the chat is not shown in the chat list until they accept
        let result = try? await extAttr.sendEventAsync(recipient: pubkey, alias: alias, chatting: true)
        if let result {
            MSLogger.info("Contact send extAttr success: \(result)", category: .contact)
        }
        return result?.success == true
    }

    private func updateExtensionChat() {
        let name = userEntity?.userName
        let alias = aliasTextField.text?.trimmed
        extensionService.updateExtensionChat(key: pubkey, name: name, alias: alias)
    }
}
