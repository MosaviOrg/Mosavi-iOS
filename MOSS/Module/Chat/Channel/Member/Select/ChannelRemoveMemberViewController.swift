//
//  ChannelRemoveMemberViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit

final class ChannelRemoveMemberViewController: BaseChannelMemberSelectViewController {
    var membersDidChangeHandler: (() -> Void)?

    init(channelId: String) {
        super.init(channelId: channelId, dataProvider: nil)
        selectedFilterType = Self.initialFilterType(channelId: channelId)
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "group_manage_admin_remove_btn".localized
        memberListView.mode = .select(layoutStyle: .removable)
    }

    override var searchMode: ChatMemberSearchView.Mode {
        return .channelRemove
    }

    override var emptyText: String {
        return "empty_list_no_removable_members".localized
    }

    override func shouldSelectMember(pubkey: String) -> Bool {
        return ChatMemberOperationValidator.validateBatchMemberCount(bottomView.selectedModels.count + 1)
    }

    override func membersForDisplay(from members: [ChannelMemberListModel]) -> [ChannelMemberListModel] {
        guard let selfMember = ChannelMemberOpr.shared.findSelf(channelId: channelId) else {
            return []
        }
        let selfPubkey = AccountServiceInstance()?.loginPubkey
        switch selfMember.role {
        case .owner:
            // Owner: can remove admins and regular members; self/owner are not shown.
            return members.filter { $0.pubkey != selfPubkey && $0.role != .owner }
        case .admin:
            // Admin: can only remove regular members.
            return members.filter { $0.pubkey != selfPubkey && $0.role == .member }
        case .member:
            return []
        }
    }

    override func didConfirmSelection(selectedPubkeys: [String]) {
        guard !selectedPubkeys.isEmpty else {
            return
        }
        MSAlert.showAlert(
            title: "group_manage_admin_remove_btn".localized,
            message: "channel_member_list_remove_confirm_popup_content".localized,
            rightActionTitle: "group_manage_admin_remove_btn".localized,
            rightActionColor: .error6,
            rightHandler: { [weak self] in
                self?.removeMembers(selectedPubkeys)
            }
        )
    }

    private func removeMembers(_ pubkeys: [String]) {
        beginLoading()
        Task {
            do {
                try await channelService?.removeMember(id: channelId, members: pubkeys)
                await MainActor.run {
                    self.endLoading()
                    let handler = self.membersDidChangeHandler
                    self.navigationController?.dismiss(animated: true) {
                        handler?()
                    }
                }
            } catch {
                ChatELog("Channel remove member error: \(error)")
                await MainActor.run {
                    self.endLoading()
                    error.showApiErrorToast()
                }
            }
        }
    }

    private static func initialFilterType(channelId: String) -> ChannelMemberFilterType {
        guard let selfMember = ChannelMemberOpr.shared.findSelf(channelId: channelId) else {
            return .member
        }
        return selfMember.role == .owner ? .all : .member
    }
}
