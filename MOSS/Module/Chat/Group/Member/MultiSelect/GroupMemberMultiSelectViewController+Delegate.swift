//
//  GroupMemberMultiSelectViewController+Delegate.swift
//  MOSS
//

import MossClientUI
import MossKit

extension GroupMemberMultiSelectViewController: GroupChatMemberListViewDelegate {
    func didSelectedSearch() {
        beginSearch()
    }

    func shouldSelectContact(model: ChatMemberModel) -> Bool {
        return shouldSelectMember(pubkey: model.pubkey)
    }

    func didSelectedContact(model: ChatMemberModel) {
        bottomView.addModel(model: model)
    }

    func didUnselectedContact(model: ChatMemberModel) {
        bottomView.removeModel(model: model)
    }

    func getMemberModelState(pubkey: String) -> ChatMemberModel.State {
        return memberModelState(pubkey: pubkey)
    }
}

extension GroupMemberMultiSelectViewController: ChatSelectBottomViewDelegate {
    func didUnselectedMember(model: ChatSelectBottomItem) {
        memberView.changeMemberState(pubkey: model.bottomChatId, isSelected: false)
        searchView.changeModelState(pubkey: model.bottomChatId, isSelected: false)
    }

    func didClickedDoneButton() {
        finishMultiSelect()
    }
}

extension GroupMemberMultiSelectViewController: MossSearchBarDelegate {
    func searchBarCancelButtonClicked(_ searchBar: MossSearchBar) {
        searchView.clearSearch()
        endSearch()
    }

    func searchBar(_ searchBar: MossSearchBar, textDidChange searchText: String) {
        let text = searchBar.text
        if isEmptyString(text) {
            searchView.clearSearch()
        } else {
            searchView.beginSearch(text: text)
        }
    }

    func searchBarSearchButtonClicked(_ searchBar: MossSearchBar) {
        searchView.beginSearch(text: searchBar.text)
    }
}

extension GroupMemberMultiSelectViewController: ChatMemberSearchViewDelegate {
    func getSearchModelState(pubkey: String) -> ChatMemberSearchState {
        return searchModelState(pubkey: pubkey)
    }

    func shouldSelectSearchModel(pubkey: String) -> Bool {
        return shouldSelectMember(pubkey: pubkey)
    }

    func searchDidCanceled() {
        endSearch()
    }

    func searchDidSelected(model searchModel: SearchUserModel) {
        let pubkey = searchModel.chatID
        let model = GroupChatMemberModel(pubkey: pubkey, groupId: groupId)
        bottomView.addModel(model: model)
        memberView.changeMemberState(pubkey: pubkey, isSelected: true)
    }

    func searchDidUnselected(pubkey: String) {
        bottomView.selectedModels.removeAll { model in
            return model.bottomChatId == pubkey
        }
        bottomView.removeModel(pubkey: pubkey)
        memberView.changeMemberState(pubkey: pubkey, isSelected: false)
    }
}
