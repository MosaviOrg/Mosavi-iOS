//
//  GroupMyAliasViewController+Action.swift
//  MOSS
//

import MossClientUI
import Foundation

extension ChatMyAliasViewController {
    @objc func doneButtonAction() {
        aliasView.textField.resignFirstResponder()

        var alias: String = ""
        if let aliasText = aliasView.textField.text?.trimmed, aliasText.count > 0 {
            alias = aliasText
        }
        guard verifySensitiveContent(alias) else {
            MSAlert.showToast(title: "universal_name_cannot_contain_mosavi".localized)
            return
        }

        updateAlias(alias)
    }

    private func updateAlias(_ alias: String) {
        let loadingView = MSAlert.loadingToast(from: self)
        loadingView.presentAlert()

        Task {
            do {
                switch context {
                case .group(let groupId):
                    try await groupService?.updateMemberAlias(groupId: groupId, alias: alias)
                case .channel(let channelId):
                    try await channelService?.updateMemberAlias(channelId: channelId, alias: alias)
                }
                DispatchQueue.asyncMain {
                    loadingView.dismissAlert()
                    self.navigationController?.popViewController(animated: true)
                }
            } catch {
                ChatELog("Chat update alias error: \(error)")
                DispatchQueue.asyncMain {
                    loadingView.dismissAlert()
                    error.showApiErrorToast()
                }
            }
        }
    }
}
