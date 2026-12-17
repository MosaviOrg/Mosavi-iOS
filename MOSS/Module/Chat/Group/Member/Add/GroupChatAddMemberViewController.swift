//
//  GroupChatAddMemberViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import Foundation
import MossKit

class GroupChatAddMemberViewController: BaseAddMemberViewController {

    let groupId: String
    init(groupId: String) {
        self.groupId = groupId
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var chatId: String? {
        return groupId
    }

    override var pageTitle: String {
        return "group_select_member_list_title_add".localized
    }

    override var contactListMode: ChatAddMemberContactListView.Mode {
        return .addGroupMember
    }

    override var searchMode: ChatMemberSearchView.Mode {
        return .contact
    }

    override func isMemberDisabled(pubkey: String) -> Bool {
        return memberView.existingMemberPubkeyList.contains(pubkey)
    }

    override func shouldSelectMember(pubkey: String) -> Bool {
        let selectedCount = bottomView.selectedModels.count + 1
        guard ChatMemberOperationValidator.validateGroupMemberCount(
            groupId: groupId,
            selectedCount: selectedCount
        ) else {
            return false
        }
        return ChatMemberOperationValidator.validateBatchMemberCount(selectedCount)
    }

    override func finishAddMember() {
        let selectedPubkeyList = bottomView.selectedModels.compactMap { model in
            return model.bottomChatId
        }

        let loadingView = MSAlert.loadingToast(from: self)
        loadingView.presentAlert()

        Task {
            do {
                let selfMemberEntity = GroupMemberOpr.shared.findSelf(groupId: groupId)
                // member use inviteMember, admin or owner use addMember
                if selfMemberEntity?.role == .member {
                    try await groupService?.inviteMemberV2(id: groupId, members: selectedPubkeyList)
                } else {
                    try await groupService?.addMemberV2(id: groupId, members: selectedPubkeyList)
                }
                DispatchQueue.asyncMain {
                    loadingView.dismissAlert()
                    self.navigationController?.dismiss(animated: true)
                }
            } catch {
                ChatELog("AddMember error: \(error)")
                DispatchQueue.asyncMain {
                    loadingView.dismissAlert()
                    error.showApiErrorToast()
                }
            }
        }
    }
}
