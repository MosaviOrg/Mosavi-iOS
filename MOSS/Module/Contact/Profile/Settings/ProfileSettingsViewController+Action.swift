//
//  ProfileSettingsViewController+Action.swift
//  MOSS
//

import MossClientUI
import MossClientCore
import Foundation
import MossClientRelay

extension ProfileSettingsViewController {
    func enterEditPage() {
        var editVC: ContactEditViewController
        if let userEntity {
            editVC = ContactEditViewController(userEntity: userEntity)
        } else {
            editVC = ContactEditViewController(pubkey: pubkey)
        }
        editVC.modalPresentationStyle = .fullScreen
        present(editVC, animated: true)
    }

    func enterSharePage() {

    }

    func blockAction(isOn: Bool) {
        if !isOn {
            Task {
                await blockContact(block: false)
            }
            return
        }
        var config: MSSheetConfiguration = .default()
        config.messageText = "profile_block_confirm_desc".localized
        config.redButtonText = "block_button".localized
        config.redButtonAction = { [weak self] in
            Task {
                await self?.blockContact(block: true)
            }
        }
        config.didCloseAction = { [weak self] in
            self?.refreshContact()
        }
        MSSheet.showSheet(config: config)
    }

    func enterReportPage() {}

    func deleteAction() {
        var config: MSSheetConfiguration = .default()
        config.messageText = "delete_contact_popup_desc".localized
        config.redButtonText = "universal_delete".localized
        config.redButtonAction = { [weak self] in
            Task {
                await self?.deleteContact()
            }
        }
        MSSheet.showSheet(config: config)
    }

    // MARK: Private
    private func blockContact(block: Bool) async {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return
        }
        let loadingView = MSAlert.loadingToast(from: self)
        loadingView.presentAlert()
        let result = try? await ContactService.sendRelationship(
            recipient: pubkey,
            operation: .block(block),
            keyPair: keyPair
        )
        DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(1)) {
            loadingView.dismissAlert()
            if let result {
                MSLogger.info("Contact delete extAttr success: \(result)", category: .contact)
            } else {
                MSAlert.showNetworkErrorToast()
            }
            self.refreshContact()
        }
    }

    private func deleteContact() async {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return
        }
        let loadingView = MSAlert.loadingToast(from: self)
        loadingView.presentAlert()
        // Delete the contact
        let result = try? await ContactService.sendRelationship(
            recipient: pubkey,
            operation: .delete(true),
            keyPair: keyPair
        )
        // Also update ChatExtAttr: deletedMsgAt chatting
        let chatExtAttr = SendChatExtAttr(keyPair: keyPair)
        _ = try? await chatExtAttr.sendEventAsync(recipient: pubkey, deletedMsgAt: Int64(Date().currentTimestamp), chatting: false)

        DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(1)) {
            loadingView.dismissAlert()
            if let result {
                MSLogger.info("Contact delete extAttr success: \(result)", category: .contact)
                self.navigationController?.popToRootViewController(animated: true)
            } else {
                MSAlert.showNetworkErrorToast()
            }
        }
    }
}
