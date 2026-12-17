//
//  ChannelAdminSelectViewController.swift
//  MOSS
//

import MossClientUI
import MossKit

final class ChannelAdminSelectViewController: BaseChannelMemberSelectViewController {
    struct Configuration {
        let channelId: String
        let adminPubkeys: [String]
        /// Callback after tapping Done and it succeeds
        let completion: ((Bool) -> Void)?
    }

    let config: Configuration
    init(config: Configuration) {
        self.config = config
        super.init(channelId: config.channelId)
        selectedFilterType = .nonHidden
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "channel_profile_manage_admin_select_members_list_title".localized
    }

    override var searchMode: ChatMemberSearchView.Mode {
        return .channelAdmin
    }

    override func shouldSelectMember(pubkey: String) -> Bool {
        let selectedCount = bottomView.selectedModels.count + 1
        guard ChatMemberOperationValidator.validateChannelAdminCount(
            currentAdminCount: config.adminPubkeys.count,
            selectedCount: selectedCount
        ) else {
            return false
        }
        return ChatMemberOperationValidator.validateBatchMemberCount(selectedCount)
    }

    override func membersForDisplay(from members: [ChannelMemberListModel]) -> [ChannelMemberListModel] {
        return members.filter { $0.role != .owner }
    }

    override func selectionState(for member: ChannelMemberListModel) -> ChatMemberModel.State {
        if config.adminPubkeys.contains(member.pubkey) {
            return .disable
        }
        return super.selectionState(for: member)
    }

    override func searchModelState(pubkey: String) -> ChatMemberSearchState {
        if config.adminPubkeys.contains(pubkey) {
            return .disable
        }
        return super.searchModelState(pubkey: pubkey)
    }

    override func didConfirmSelection(selectedPubkeys: [String]) {
        guard !selectedPubkeys.isEmpty else {
            return
        }
        addAdmins(selectedPubkeys)
    }

    private func addAdmins(_ pubkeys: [String]) {
        beginLoading()
        Task {
            do {
                try await channelService?.addAdmin(channelId: channelId, admins: pubkeys)
                await MainActor.run {
                    self.endLoading()
                    self.navigationController?.dismiss(animated: true) {
                        self.config.completion?(true)
                    }
                }
            } catch {
                ChatELog("Channel add admin error: \(error)")
                await MainActor.run {
                    self.endLoading()
                    error.showApiErrorToast()
                }
            }
        }
    }
}
