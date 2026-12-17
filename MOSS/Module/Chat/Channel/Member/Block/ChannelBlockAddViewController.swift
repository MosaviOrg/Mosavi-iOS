//
//  ChannelBlockAddViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit

/// Select and blacklist channel members in batch.
final class ChannelBlockAddViewController: BaseChannelMemberSelectViewController {
    private let blockSuccessAction: (() -> Void)?

    init(channelId: String, blockSuccessAction: (() -> Void)? = nil) {
        self.blockSuccessAction = blockSuccessAction
        super.init(channelId: channelId)
        selectedFilterType = Self.initialFilterType(channelId: channelId)
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "channel_profile_manage_ban_select_members_page_title".localized
        memberListView.mode = .select(layoutStyle: .selectable)
        configureBottomView()
    }

    override var searchMode: ChatMemberSearchView.Mode {
        return .channelBlockAdd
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
            // Owner can blacklist admins and regular members; self/owner are not shown.
            return members.filter { $0.pubkey != selfPubkey && $0.role != .owner }
        case .admin:
            // Admin can only blacklist regular members.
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
            title: "channel_profile_manage_ban_menu".localized,
            message: "channel_ban_confirm_popup_content".localized,
            messageTextAlignment: .left,
            rightActionTitle: "universal_ok_button".localized,
            rightActionColor: .error6,
            rightHandler: { [weak self] in
                MSAlert.dismissAlert()
                self?.blockMembers(selectedPubkeys)
            }
        )
    }
}

private extension ChannelBlockAddViewController {
    func configureBottomView() {
        bottomView.actionTitle = "channel_profile_manage_ban_menu".localized
        bottomView.enabledBackgroundColor = .brand7
        bottomView.disabledBackgroundColor = .componentStroke
        bottomView.enabledTitleColor = .white100
        bottomView.disabledTitleColor = .textColorDisabled
    }

    func blockMembers(_ pubkeys: [String]) {
        beginLoading()
        Task { [weak self] in
            guard let self else { return }
            do {
                guard let channelService else {
                    throw ChannelService.ChannelServiceError.invalidInput
                }
                _ = try await channelService.addBlacklist(
                    channelId: channelId,
                    pubkeys: pubkeys
                )
                await MainActor.run {
                    self.endLoading()
                    self.navigationController?.dismiss(
                        animated: true,
                        completion: self.blockSuccessAction
                    )
                }
            } catch {
                ChatELog("Channel block members error: \(error)")
                await MainActor.run {
                    self.endLoading()
                    error.showApiErrorToast()
                }
            }
        }
    }

    static func initialFilterType(channelId: String) -> ChannelMemberFilterType {
        guard let selfMember = ChannelMemberOpr.shared.findSelf(channelId: channelId) else {
            return .member
        }
        return selfMember.role == .owner ? .all : .member
    }
}
