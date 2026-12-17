//
//  GroupCallMemberViewController.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class GroupCallMemberViewController: GroupMemberMultiSelectViewController {

    /// Capture the switch state when the page is created, so a remote config update cannot make constraints inconsistent within the same page.
    private let showsVersionTips = AppSettings.Call.enableNewCallVersionTips

    let config: PresentGroupCallMemberConfiguration
    init(config: PresentGroupCallMemberConfiguration) {
        self.config = config
        super.init(groupId: config.groupId)
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "group_call_select_member".localized
    }

    // MARK: - UI

    override func buildConstaints() {
        super.buildConstaints()
        guard showsVersionTips else { return }
        versionTipsView.snp.makeConstraints { make in
            if let nx_navigationBar {
                make.top.equalTo(nx_navigationBar.snp.bottom)
            } else {
                make.top.equalTo(view.safeAreaLayoutGuide.snp.top)
            }
            make.left.right.equalToSuperview().inset(16)
            make.height.greaterThanOrEqualTo(GroupCallVersionTipsView.minimumHeight)
        }
    }

    /// Check the total call participant count before selecting a member; keep the member unselected when the limit is exceeded.
    override func shouldSelectMember(pubkey: String) -> Bool {
        let maxCount = AppSettings.Call.groupCallingMaxCount
        // callingPubkeys is empty when starting a call, so the current user must be counted as a participant.
        let callingCount = config.callingPubkeys?.count ?? 1
        // When a member is tapped, the bottom selected-member list has not been updated yet, so use bottomView.selectedModels.count + 1 to account for this selection.
        let selectedCount = bottomView.selectedModels.count + 1
        if callingCount + selectedCount > maxCount {
            MSAlert.showSingleAlert(title: "group_call_select_member_limit".localized,
                                    actionTitle: "universal_ok_button".localized)
            return false
        }
        return true
    }

    override func finishMultiSelect() {
        let selectedPubkeyList = bottomView.selectedModels.compactMap { model in
            return model.bottomChatId
        }
        navigationController?.dismiss(animated: true, completion: { [weak self] in
            // Begin group call
            self?.config.completion?(selectedPubkeyList)
        })
    }

    override func memberModelState(pubkey: String) -> ChatMemberModel.State {
        if pubkey == AccountServiceInstance()?.loginPubkey {
            return .disable
        }
        if let callingPubkeys = config.callingPubkeys, callingPubkeys.contains(pubkey) {
            return .disable
        }
        return super.memberModelState(pubkey: pubkey)
    }

    override func searchModelState(pubkey: String) -> ChatMemberSearchState {
        if let callingPubkeys = config.callingPubkeys, callingPubkeys.contains(pubkey) {
            return .disable
        }
        return super.searchModelState(pubkey: pubkey)
    }

    override var viewType: GroupChatMemberListView.ViewType {
        return .groupCall
    }

    override var searchMode: ChatMemberSearchView.Mode {
        return .groupCall
    }

    /// Provide the fixed tip area to the base member selection page only when the remote config is enabled.
    override var memberListFixedHeaderView: UIView? {
        return showsVersionTips ? versionTipsView : nil
    }

    // MARK: - view

    /// Compatibility tip view for new group calls, pinned between the navigation bar and the scrollable member list.
    private lazy var versionTipsView: GroupCallVersionTipsView = {
        return GroupCallVersionTipsView()
    }()
}
