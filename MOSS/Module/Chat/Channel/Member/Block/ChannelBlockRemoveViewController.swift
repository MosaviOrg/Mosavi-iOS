//
//  ChannelBlockRemoveViewController.swift
//  MOSS
//

import MossClientUI
import MossKit

/// Select and remove users from the channel blacklist in batch.
final class ChannelBlockRemoveViewController: BaseChannelMemberSelectViewController {
    private let removeSuccessAction: (() -> Void)?

    init(
        channelId: String,
        dataProvider: ChannelMemberListDataProvider,
        removeSuccessAction: (() -> Void)? = nil
    ) {
        self.removeSuccessAction = removeSuccessAction
        super.init(channelId: channelId, dataProvider: dataProvider)
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "channel_profile_manage_ban_remove_members_page_title".localized
        memberListView.showsSectionHeaders = false
        memberListView.mode = .select(layoutStyle: .selectable)
        configureBottomView()
    }

    override var searchMode: ChatMemberSearchView.Mode {
        return .channelBlockRemove
    }

    override func shouldSelectMember(pubkey: String) -> Bool {
        return ChatMemberOperationValidator.validateBatchMemberCount(bottomView.selectedModels.count + 1)
    }

    override func didConfirmSelection(selectedPubkeys: [String]) {
        guard !selectedPubkeys.isEmpty else {
            return
        }
        MSAlert.showAlert(
            title: "channel_profile_manage_ban_list_remove_btn".localized,
            message: "channel_profile_manage_ban_list_remove_popup_content".localized,
            rightActionTitle: "universal_ok_button".localized,
            rightHandler: { [weak self] in
                MSAlert.dismissAlert()
                self?.removeBlockMembers(selectedPubkeys)
            }
        )
    }
}

private extension ChannelBlockRemoveViewController {
    func configureBottomView() {
        bottomView.actionTitle = "channel_profile_manage_ban_list_remove_btn".localized
        bottomView.enabledBackgroundColor = .error6
        bottomView.disabledBackgroundColor = .componentStroke
        bottomView.enabledTitleColor = .white100
        bottomView.disabledTitleColor = .textColorDisabled
    }

    func removeBlockMembers(_ pubkeys: [String]) {
        beginLoading()
        Task { [weak self] in
            guard let self else { return }
            do {
                guard let channelService else {
                    throw ChannelService.ChannelServiceError.invalidInput
                }
                try await channelService.removeBlacklist(
                    channelId: channelId,
                    pubkeys: pubkeys
                )
                await MainActor.run {
                    self.endLoading()
                    self.navigationController?.dismiss(
                        animated: true,
                        completion: self.removeSuccessAction
                    )
                }
            } catch {
                ChatELog("Channel remove block members error: \(error)")
                await MainActor.run {
                    self.endLoading()
                    error.showApiErrorToast()
                }
            }
        }
    }
}
