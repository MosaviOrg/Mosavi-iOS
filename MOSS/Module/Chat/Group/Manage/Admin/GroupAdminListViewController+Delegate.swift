//
//  GroupAdminListViewControlle+Delegate.swift
//  MOSS
//

import MossClientUI
import MossKit

extension GroupAdminListViewController: ChatAdminListMemberViewDelegate {
    func groupAdminListMemberViewDidSelectAdd(_ memberView: ChatAdminListMemberView) {
        let config = GroupAdminSelectViewController.Configuration(
            groupId: groupId,
            adminPubkeys: viewModel.adminPubkeys,
            completion: { [weak self] success in
                self?.groupAddAminFinish(success: success)
            })
        let adminSelectVC = GroupAdminSelectViewController(config: config)
        let groupNav = ChatBaseNavigationController(rootViewController: adminSelectVC)
        Responder.topNavigationController?.present(groupNav, animated: true)
    }

    func groupAdminListMemberView(
        _ memberView: ChatAdminListMemberView,
        didSelectRemove adminInfo: ChatAdminListMemberInfo
    ) {
        var config: MSSheetConfiguration = .default()
        config.messageText = String(format: "group_manage_admin_remove_confirm_tip".localized, adminInfo.name)
        config.redButtonText = "group_manage_admin_remove_permissions_btn".localized
        config.redButtonAction = { [weak self] in
            self?.groupRemoveAdmin(pubkey: adminInfo.pubkey)
        }
        MSSheet.showSheet(config: config)
    }
}

extension GroupAdminListViewController {

    func groupAddAminFinish(success: Bool) {
        if success {
            reloadData()
            MSAlert.showDoneToast(title: "friend_request_status_added".localized)
        }
    }

    func groupRemoveAdmin(pubkey: String) {
        Task { @MainActor in
            let loadingView = MSAlert.loadingToast(from: self)
            loadingView.presentAlert()

            do {
                try await groupService?.removeAdmin(id: groupId, admin: pubkey)
                loadingView.dismissAlert()
                reloadData()
                MSAlert.showDoneToast(title: "group_manage_admin_removed_toast".localized)
            } catch {
                ChatELog("Remove admin for group: \(groupId), error: \(error)")
                loadingView.dismissAlert()
                error.showApiErrorToast()
            }
        }
    }
}
