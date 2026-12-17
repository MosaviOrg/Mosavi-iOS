//
//  GroupChatCreateViewController.swift
//  MOSS
//

import Foundation
import MossKit

class GroupChatCreateViewController: BaseAddMemberViewController {

    let fromPubkey: String?
    init(fromPubkey: String?) {
        self.fromPubkey = fromPubkey
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var pageTitle: String {
        return "group_select_member_list_title_add".localized
    }

    override var contactListMode: ChatAddMemberContactListView.Mode {
        return .createGroup
    }

    override var searchMode: ChatMemberSearchView.Mode {
        return .contact
    }

    override var memberFromPubkey: String? {
        return fromPubkey
    }

    override func isMemberDisabled(pubkey: String) -> Bool {
        if pubkey == AccountServiceInstance()?.loginPubkey {
            return true
        }
        if pubkey == fromPubkey {
            return true
        }
        return false
    }

    override func shouldSelectMember(pubkey: String) -> Bool {
        let selectedCount = bottomView.selectedModels.count + 1
        // The current user automatically becomes the owner when creating a group; when creating from a DM, the other party is also preselected.
        let currentMemberCount = 1 + (fromPubkey == nil ? 0 : 1)
        guard ChatMemberOperationValidator.validateGroupMemberCount(
            currentMemberCount: currentMemberCount,
            selectedCount: selectedCount
        ) else {
            return false
        }
        let batchMemberCount = selectedCount + (fromPubkey == nil ? 0 : 1)
        return ChatMemberOperationValidator.validateBatchMemberCount(batchMemberCount)
    }

    override func finishAddMember() {
        var pubkeyList = bottomView.selectedModels.compactMap { model in
            return model.bottomChatId
        }
        if let fromPubkey {
            pubkeyList.insert(fromPubkey, at: 0)
        }
        let config = GroupChatEditInfoViewController.Configuration(
            enterFrom: .create,
            selectedPubkeyList: pubkeyList
        )
        let vc = GroupChatEditInfoViewController(configuration: config)
        navigationController?.pushViewController(vc, animated: true)
    }
}
