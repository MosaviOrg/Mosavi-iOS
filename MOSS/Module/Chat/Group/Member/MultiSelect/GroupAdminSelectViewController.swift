//
//  GroupAdminSelectViewController.swift
//  MOSS
//

import MossClientUI

class GroupAdminSelectViewController: GroupMemberMultiSelectViewController {

    struct Configuration {
        let groupId: String
        let adminPubkeys: [String]
        /// Callback after admins are added successfully when Done is tapped
        let completion: ((Bool) -> Void)?
    }

    let config: Configuration
    init(config: Configuration) {
        self.config = config
        super.init(groupId: config.groupId)
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "group_manage_admin_select_members_list_title".localized
    }

    override func shouldSelectMember(pubkey: String) -> Bool {
        let selectedCount = bottomView.selectedModels.count + 1
        guard ChatMemberOperationValidator.validateGroupAdminCount(
            currentAdminCount: config.adminPubkeys.count,
            selectedCount: selectedCount
        ) else {
            return false
        }
        return ChatMemberOperationValidator.validateBatchMemberCount(selectedCount)
    }

    override func finishMultiSelect() {
        let selectedPubkeyList = bottomView.selectedModels.compactMap { model in
            return model.bottomChatId
        }
        groupAddAmin(pubkeys: selectedPubkeyList)
    }

    func groupAddAmin(pubkeys: [String]) {
        Task { @MainActor [self] in
            let loadingView = MSAlert.loadingToast(from: self)
            loadingView.presentAlert()
            do {
                try await groupService?.addAmin(id: groupId, admins: pubkeys)
                loadingView.dismissAlert()

                navigationController?.dismiss(animated: true) { [weak self] in
                    self?.config.completion?(true)
                }
            } catch {
                ChatELog("Add admin for group: \(groupId), error: \(error)")
                loadingView.dismissAlert()
                error.showApiErrorToast()
            }
        }
    }

    override func memberModelState(pubkey: String) -> ChatMemberModel.State {
        if pubkey == AccountServiceInstance()?.loginPubkey {
            return .disable
        }
        if config.adminPubkeys.contains(pubkey) {
            return .disable
        }
        return super.memberModelState(pubkey: pubkey)
    }

    override func searchModelState(pubkey: String) -> ChatMemberSearchState {
        if config.adminPubkeys.contains(pubkey) {
            return .disable
        }
        return super.searchModelState(pubkey: pubkey)
    }

    override var viewType: GroupChatMemberListView.ViewType {
        return .groupAdmin
    }

    override var searchMode: ChatMemberSearchView.Mode {
        return .groupAdmin
    }
}
