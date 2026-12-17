//
//  DMChatDetailViewController+Action.swift
//  MOSS
//

import MossClientUI
import MossClientNet

import MossClientDB
import MossKit

extension DMChatDetailViewController {
    func userAvatarAction(userPubkey: String) {
        ContactServiceInstance()?.pushContactProfile(with: userPubkey)
    }

    func userPlusAction() {
        // Enter group create page
        GroupService.presentGroupCreate(fromPubkey: pubkeyHex)
    }

    func searchHistotyAction() {
        SearchServiceInstance()?.pushSearchMessagePage(chatID: pubkeyHex)
    }

    func muteAction(isMute: Bool) {
        guard let chatEntity else {
            return
        }
        chatOperator?.mute(id: chatEntity.id, isMute: isMute)
    }

    func stickyAction(isSticky: Bool) {
        guard let chatEntity else {
            return
        }
        chatOperator?.sticky(id: chatEntity.id, isSticky: isSticky)
    }

    func clearHistotyAction() {
        showClearHistorySheet()
    }

    func reportAction() {
        showReportSheet()
    }

    func burnAfterReadTTLAction(enable: Bool) {
        if enable {
            presentBurnAfterReadTTL()
        } else {
            closeBurnAfterRead()
        }
    }
}

extension DMChatDetailViewController {
    func presentBurnAfterReadTTL() {
        guard let chatEntity else {
            return
        }
        let burnAfterReadVC = ChatBurnAfterReadSettingsViewController(chatEntity: chatEntity)
        burnAfterReadVC.modalPresentationStyle = .fullScreen
        present(burnAfterReadVC, animated: true) { [weak self] in
            self?.tableView.reloadData()
        }
    }

    private func showClearHistorySheet() {
        MSSheet.showSheetWithoutTitle(from: self) { sheet in
            sheet.addItemView(
                title: "chat_details_clear_history".localized,
                titleColor: .error6
            ) { [weak self] in
                guard let self else { return }
                chatOperator?.clearChatHistory(id: pubkeyHex)
            }
            sheet.addSeparatorView()
            sheet.addCancelItemView()
        }
    }

    private func showReportSheet() {
        var config = MSSheetConfiguration.default()
        config.messageText = "chat_details_report_spam_popup_desc".localized
        config.redButtonText = "chat_details_report_spam_popup_menu_report".localized
        config.redButtonAction = { [weak self] in
            self?.reportChat()
        }
        MSSheet.showSheet(config: config)
    }

    private func reportChat() {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return
        }
        Task { @MainActor in
            do {
                let apiServicce = MossApiService(keyPair: keyPair)
                try await apiServicce.submitSpamContact(pubkey: pubkeyHex)
                ChatILog("Report dm success")
                MSAlert.showDoneToast()
            } catch {
                ChatELog("Report dm error: \(error)")
                MSAlert.showNetworkErrorToast()
            }
        }
    }

    private func closeBurnAfterRead() {
        // Check the friendship with the user
        guard ContactRelationshipOpr.shared.isFriend(pubkey: pubkeyHex) else {
            // If not friends, prompt the user
            MSAlert.showSingleAlert(title: "chat_disappear_msg_relationship_error_popup_content".localized)
            tableView.reloadData()
            return
        }
        let loadingView = MSAlert.loadingToast(from: self)
        loadingView.presentAlert()

        Task { @MainActor in
            do {
                try await BARService?.closeBurnAfterRead(id: pubkeyHex, chatType: .dm)
                loadingView.dismissAlert()
                // Set successfully; refresh the UI via notification
//                reloadData()
            } catch {
                ChatELog("DMChatDetailViewController Close burn after read error: \(error)")
                loadingView.dismissAlert()
                tableView.reloadData()
                MSAlert.showNetworkErrorToast()
            }
        }
    }
}
