//
//  ChannelOwnerSelectListViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit

final class ChannelOwnerSelectListViewController: BaseChannelMemberListViewController {

    init(channelId: String) {
        super.init(channelId: channelId)
        selectedFilterType = .nonHidden
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "channel_transfer_select_new_owner_page_title".localized
        navigationItem.leftBarButtonItem = .init(
            image: .closeBlack24,
            style: .plain,
            target: self,
            action: #selector(closeButtonAction)
        )
    }

    override func didSelectMember(pubkey: String) {
        guard pubkey != AccountServiceInstance()?.loginPubkey else {
            return
        }
        let name = ChannelMemberOpr.shared.findChannelUserName(channelId: channelId, pubkey: pubkey)
        let title = String(format: "channel_transfer_invite_new_owner_confirm_popup_content".localized, name)
        MSAlert.showAlert(title: title, rightHandler: { [weak self] in
            self?.confirmOwnerTransfer(pubkey: pubkey)
        })
    }

    override var searchMode: ChatMemberSearchView.Mode {
        return .channelNonHidden
    }

    override func searchModelState(pubkey: String) -> ChatMemberSearchState {
        if pubkey == AccountServiceInstance()?.loginPubkey {
            return .disable
        }
        return .unselect
    }

    override func membersForDisplay(from members: [ChannelMemberListModel]) -> [ChannelMemberListModel] {
        guard let selfPubkey = AccountServiceInstance()?.loginPubkey else {
            return members
        }
        return members.filter { $0.pubkey != selfPubkey }
    }

    override func rebuildSections() {
        super.rebuildSections()
        refreshEmptyView()
    }

    private func refreshEmptyView() {
        if displaySections.isEmpty {
            memberListView.addEmptyView(emptyImage: .defaultData, emptyText: "empty_list_no_selectable_members".localized)
        } else {
            memberListView.removeEmptyView()
        }
    }

    @objc
    private func closeButtonAction() {
        closePage()
    }

    private func confirmOwnerTransfer(pubkey: String) {
        beginLoading()
        Task { @MainActor [weak self] in
            guard let self else { return }
            do {
                try await channelService?.changeChannelOwner(channelId: channelId, targetPubkey: pubkey)
                endLoading()
                closePage()
            } catch {
                endLoading()
                error.showApiErrorToast()
            }
        }
    }

    private func closePage() {
        if navigationController?.presentingViewController != nil {
            navigationController?.dismiss(animated: true)
        } else {
            navigationController?.popViewController(animated: true)
        }
    }
}
