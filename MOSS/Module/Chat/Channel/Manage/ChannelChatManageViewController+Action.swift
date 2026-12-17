//
//  ChannelChatManageViewController+Action.swift
//  MOSS
//

import MossClientUI
import MossKit

extension ChannelChatManageViewController {
    func changeChannelPublicSearch(enabled: Bool) {
        beginLoading()
        Task { [weak self] in
            guard let self else { return }
            do {
                try await channelService?.updateChannelPublicSearch(
                    channelId: channelId,
                    enabled: enabled
                )
                await MainActor.run {
                    self.endLoading()
                }
            } catch {
                await MainActor.run {
                    self.endLoading()
                    self.tableView.reloadData()
                    error.showApiErrorToast()
                }
            }
        }
    }

    func changeChannelAllMute(enabled: Bool) {
        beginLoading()
        Task { [weak self] in
            guard let self else { return }
            do {
                try await channelService?.updateChannelAllMuted(
                    channelId: channelId,
                    enabled: enabled
                )
                await MainActor.run {
                    self.endLoading()
                    if enabled {
                        MSAlert.showToast(title: "channel_profile_manage_mute_all_members_enabled_toast".localized)
                    }
                }
            } catch {
                await MainActor.run {
                    self.endLoading()
                    self.tableView.reloadData()
                    error.showApiErrorToast()
                }
            }
        }
    }

    func enterChannelTransferPage() {
        guard selfMemberEntity.role == .owner else {
            return
        }
        ChannelService.presentChannelChangeOwner(channelId: channelId)
    }

    func enterChannelAdminPage() {
        guard selfMemberEntity.role == .owner || selfMemberEntity.role == .admin else {
            return
        }
        let listVC = ChannelAdminListViewController(channelId: channelId)
        navigationController?.pushViewController(listVC, animated: true)
    }

    func enterChannelBlockPage() {
        guard selfMemberEntity.role == .owner || selfMemberEntity.role == .admin else {
            return
        }
        let listVC = ChannelBlockListViewController(channelId: channelId)
        navigationController?.pushViewController(listVC, animated: true)
    }

    func showChannelDisbandSheet() {
        var config = MSSheetConfiguration.default()
        config.messageText = "channel_profile_manage_dissolve_channel_btn".localized
        config.redButtonText = "group_manage_disband_popup_btn".localized
        config.redButtonAction = { [weak self] in
            self?.disbandChannel()
        }
        MSSheet.showSheet(config: config)
    }

    private func disbandChannel() {
        beginLoading()
        Task { [weak self] in
            guard let self else { return }
            do {
                try await channelService?.disbandChannel(channelId: channelId)
                await MainActor.run {
                    self.endLoading()
                    self.navigationController?.popToRootViewController(animated: true)
                }
            } catch {
                await MainActor.run {
                    self.endLoading()
                    error.showApiErrorToast()
                }
            }
        }
    }
}
