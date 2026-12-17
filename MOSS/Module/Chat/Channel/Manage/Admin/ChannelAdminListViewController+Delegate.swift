//
//  ChannelAdminListViewController+Delegate.swift
//  MOSS
//

import MossClientUI
import MossKit

extension ChannelAdminListViewController: ChatAdminListMemberViewDelegate {
    func groupAdminListMemberViewDidSelectAdd(_ memberView: ChatAdminListMemberView) {
        presentAdminSelectPage()
    }

    func groupAdminListMemberView(
        _ memberView: ChatAdminListMemberView,
        didSelectRemove adminInfo: ChatAdminListMemberInfo
    ) {
        var config: MSSheetConfiguration = .default()
        config.messageText = String(format: "channel_profile_manage_admin_remove_confirm_tip".localized, adminInfo.name)
        config.redButtonText = "channel_profile_manage_admin_remove_permissions_btn".localized
        config.redButtonAction = { [weak self] in
            self?.channelRemoveAdmin(pubkey: adminInfo.pubkey)
        }
        MSSheet.showSheet(config: config)
    }
}

extension ChannelAdminListViewController {
    func presentAdminSelectPage() {
        let config = ChannelAdminSelectViewController.Configuration(
            channelId: channelId,
            adminPubkeys: viewModel.adminPubkeys,
            completion: { [weak self] success in
                self?.channelAddAdminFinish(success: success)
            }
        )
        let selectVC = ChannelAdminSelectViewController(config: config)
        let channelNav = ChatBaseNavigationController(rootViewController: selectVC)
        navigationController?.present(channelNav, animated: true)
    }
}

private extension ChannelAdminListViewController {
    func channelAddAdminFinish(success: Bool) {
        if success {
            reloadData()
            MSAlert.showDoneToast(title: "universal_done_button".localized)
        }
    }

    func channelRemoveAdmin(pubkey: String) {
        beginLoading()
        Task { @MainActor in
            do {
                try await channelService?.removeAdmin(channelId: channelId, admins: [pubkey])
                endLoading()
                reloadData()
                MSAlert.showDoneToast(title: "group_manage_admin_removed_toast".localized)
            } catch {
                ChatELog("Remove admin for channel: \(channelId), error: \(error)")
                endLoading()
                error.showApiErrorToast()
            }
        }
    }
}
