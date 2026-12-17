//
//  GroupRemoveMemberViewController.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class GroupRemoveMemberViewController: GroupMemberMultiSelectViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "group_select_member_list_title_remove".localized
    }

    override func shouldSelectMember(pubkey: String) -> Bool {
        return ChatMemberOperationValidator.validateBatchMemberCount(bottomView.selectedModels.count + 1)
    }

    override func finishMultiSelect() {
        MSAlert.showAlert(
            title: "group_select_member_list_title_remove".localized,
            message: "group_select_member_confirm_remove_desc".localized,
            rightActionTitle: "group_select_member_confirm_remove_button".localized,
            rightActionColor: .error6,
            rightHandler: { [weak self] in
                self?.removeMember()
            }
        )
    }

    private func removeMember() {
        let selectedPubkeyList = bottomView.selectedModels.compactMap { model in
            return model.bottomChatId
        }

        let loadingView = MSAlert.loadingToast(from: self)
        loadingView.presentAlert()

        Task {
            do {
                try await groupService?.removeMemberV2(id: groupId, members: selectedPubkeyList)
                DispatchQueue.asyncMain {
                    loadingView.dismissAlert()
                    self.navigationController?.dismiss(animated: true)
                }
            } catch {
                ChatELog("RemoveMember error: \(error)")
                DispatchQueue.asyncMain {
                    loadingView.dismissAlert()
                    error.showApiErrorToast()
                }
            }
        }
    }
}
