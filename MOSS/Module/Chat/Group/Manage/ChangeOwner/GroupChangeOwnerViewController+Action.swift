//
//  GroupChangeOwnerViewController+Action.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit

extension GroupChangeOwnerViewController {
    func cancel() {
        guard let info else {
            return
        }
        let applyId = info.applyId
        let targetPubkey = info.targetPubkey
        ChatDLog("cancel change group owner, applyId: \(applyId)")
        let name = GroupMemberOpr.shared.findGroupUserName(groupId: groupId, pubkey: targetPubkey)
        let title = "group_transfer_ownership_page_withdraw_invitation_confirm_popup_content".localizedFormat(name)
        MSAlert.showAlert(
            title: title,
            rightActionTitle: "universal_ok_button".localized,
            rightHandler: { [weak self] in
                self?.performCancel(applyId: applyId)
            })
    }

    private func performCancel(applyId: String) {
        ChatDLog("perform cancel change group owner, applyId: \(applyId)")
        Task { @MainActor [weak self] in
            guard let self else { return }
            beginLoading()
            do {
                try await groupService?.cancelChangeGroupOwner(groupId: groupId, applyId: applyId)
                // success, dismiss page
                endLoading()
                dismiss()
                ChatDLog("cancel change group owner success, applyId: \(applyId)")
            } catch {
                handleActionError(error, action: "cancel")
            }
        }
    }

    func accept() {
        guard let info else {
            return
        }
        let applyId = info.applyId
        ChatDLog("accept change group owner, applyId: \(applyId)")
        Task { @MainActor [weak self] in
            guard let self else { return }
            beginLoading()
            do {
                try await groupService?.acceptChangeGroupOwner(groupId: groupId, applyId: applyId)
                // success, dismiss page
                endLoading()
                dismiss()
                ChatDLog("accept change group owner success, applyId: \(applyId)")
            } catch {
                handleActionError(error, action: "accept")
            }
        }
    }

    func reject() {
        guard let info else {
            return
        }
        let applyId = info.applyId
        ChatDLog("reject change group owner, applyId: \(applyId)")
        Task { @MainActor [weak self] in
            guard let self else { return }
            beginLoading()
            do {
                try await groupService?.rejectChangeGroupOwner(groupId: groupId, applyId: applyId)
                // success, dismiss page
                endLoading()
                dismiss()
                ChatDLog("reject change group owner success, applyId: \(applyId)")
            } catch {
                handleActionError(error, action: "reject")
            }
        }
    }

    @MainActor
    private func handleActionError(_ error: Swift.Error, action: String) {
        ChatELog("\(action) change group owner error: \(error)")
        endLoading()
        let shouldDismiss = error.mossApiCode == .ownerTransferInvalidated
        error.showApiErrorToast(from: self.navigationController)
        guard shouldDismiss else { return }
        dismiss()
    }
}
