//
//  GroupOwnerSelectViewController.swift
//  MOSS
//

import MossClientUI

class GroupOwnerSelectViewController: GroupMemberSelectViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "group_transfer_select_new_owner_page_title".localized
    }

    override func didSelectMember(model: ChatMemberModel) {
        super.didSelectMember(model: model)
        let pubkey = model.pubkey
        let name = model.userName
        let title = "group_transfer_invite_new_owner_popup_content".localizedFormat(name)
        MSAlert.showAlert(title: title, rightHandler: { [weak self] in
            self?.changeOwner(newOwnerPubkey: pubkey)
        })
    }

    override var viewType: GroupChatMemberListView.ViewType {
        return .transfer
    }

    private func changeOwner(newOwnerPubkey: String) {
        // send request to change owner
        let loadingView = MSAlert.loadingToast(from: self)
        loadingView.presentAlert()

        Task {
            do {
                try await groupService?.changeGroupOwner(groupId: groupId, targetPubkey: newOwnerPubkey)
                DispatchQueue.asyncMain {
                    loadingView.dismissAlert()
                    self.navigationController?.dismiss(animated: true)
                }
            } catch {
                ChatELog("ChangeOwner error: \(error)")
                DispatchQueue.asyncMain {
                    loadingView.dismissAlert()
                    error.showApiErrorToast()
                }
            }
        }
    }
}
