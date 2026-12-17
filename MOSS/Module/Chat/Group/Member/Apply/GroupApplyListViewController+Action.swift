//
//  GroupApplyListViewController+Action.swift
//  MOSS
//

import MossClientUI

extension GroupApplyListViewController {

    @objc func selectAllAction() {
        viewModel.applyData.forEach { model in
            if model.state == .unselect {
                bottomView.addModel(model: model)
                model.state = .select
            }
        }
        tableView.reloadData()
    }

    func changeApplyState(pubkey: String, isSelected: Bool) {
        for model in viewModel.applyData where model.pubkey == pubkey {
            model.state = isSelected ? .select : .unselect
        }
        tableView.reloadData()
    }

    func finishApplyMember() {
        MSAlert.showAlert(
            title: "group_select_member_confirm_approve_desc".localized,
            rightActionTitle: "group_select_member_confirm_approve_button".localized,
            rightHandler: { [weak self] in
                self?.applyMember()
            }
        )
    }

    func applyMember() {
        let selectedPubkeyList = bottomView.selectedModels.compactMap { model in
            return model.bottomChatId
        }

        let loadingView = MSAlert.loadingToast(from: self)
        loadingView.presentAlert()

        Task {
            do {
                try await viewModel.applyMemberV2(selected: selectedPubkeyList)
                await MainActor.run {
                    loadingView.dismissAlert()
                    self.navigationController?.popViewController(animated: true)
                }
            } catch {
                await MainActor.run {
                    loadingView.dismissAlert()
                    error.showApiErrorToast()
                }
            }
        }
    }
}
