//
//  ChatBurnAfterReadSettingsViewController+Actions.swift
//  MOSS
//

import MossClientUI
import MossClientDB

extension ChatBurnAfterReadSettingsViewController {
    @objc func sendButtonTapped() {
        // Send the ttl event
        guard let selectedTTLContent else {
            return
        }

        // Check the friendship with the user
        if chatEntity.type == .dm, !ContactRelationshipOpr.shared.isFriend(pubkey: chatEntity.id) {
            // If not friends, prompt the user
            MSAlert.showSingleAlert(
                title: "chat_disappear_msg_relationship_error_popup_content".localized,
                handler: { [weak self] in
                    // Close the current page
                    self?.dismiss(animated: true)
                }
            )
            return
        }

        if !isTTLChange() {
            // If the selection is unchanged, no event is needed; just close the page
            self.dismiss(animated: true)
            return
        }
        let loadingView = MSAlert.loadingToast(from: self)
        loadingView.presentAlert()

        Task { @MainActor in
            do {
                try await BARService?.openBurnAfterRead(
                    id: chatEntity.id,
                    chatType: chatEntity.type,
                    ttlContent: selectedTTLContent
                )

                ChatILog("ChatBurnAfterReadSettingsViewController send BurnAfterReadTTL success")
                loadingView.dismissAlert()
                // Close the current page
                self.dismiss(animated: true)
            } catch {
                ChatELog("ChatBurnAfterReadSettingsViewController send BurnAfterReadTTL error: \(error)")
                loadingView.dismissAlert()
                error.showApiErrorToast()
            }
        }
    }

    /// After selection, updates the current TTL
    func tableCellSelected(_ cellType: ChatBurnAfterReadSettingsCellType) {
        // Update the current TTL
        if cellType == .customTime {
            customTimeView.show(in: view)
            // Must match again with matchedType, consistent with the custom cell selection logic
            if let ttlContent = selectedTTLContent,
               let matchedType = ChatBurnAfterReadSettingsCellType(ttlContent),
               matchedType == .customTime {
                customTimeView.pickerView.setTimeInSeconds(ttlContent.ttl)
            }
        } else {
            let newTTLContent = BurnAfterReadTTLContent(type: .preset, ttl: cellType.durationInSeconds)
            selectedTTLContent = newTTLContent
        }
    }

    func getTTLContent() -> BurnAfterReadTTLContent {
        guard let metadata = chatEntity.metadata else { return miniTTL() }
        let ttl = metadata.barTTL
        let type = metadata.barType
        if let ttl, let type, ttl > 0 {
            return BurnAfterReadTTLContent(type: type, ttl: ttl)
        }
        return miniTTL()
    }

    /// Default 5-minute TTL
    func miniTTL() -> BurnAfterReadTTLContent {
        return BurnAfterReadTTLContent(type: .preset, ttl: ChatBurnAfterReadSettingsCellType.fiveMinutes.durationInSeconds)
    }

    /// Whether it differs from the current TTL
    func isTTLChange() -> Bool {
        // If no ttl is set currently, treat it as changed
        guard let metadata = chatEntity.metadata else { return true }
        if selectedTTLContent?.ttl == metadata.barTTL && selectedTTLContent?.type == metadata.barType {
            return false
        }
        return true
    }
}

extension ChatBurnAfterReadSettingsViewController: ChatBurnAfterReadCustomTimeViewDelegate {
    func didSave(_ ttl: Int) {
        // Update the current TTL
        let newTTLContent = BurnAfterReadTTLContent(type: .custom, ttl: ttl)
        selectedTTLContent = newTTLContent
    }
}
