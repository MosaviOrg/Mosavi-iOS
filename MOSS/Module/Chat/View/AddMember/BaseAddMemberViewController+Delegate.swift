//
//  BaseAddMemberViewController+Delegate.swift
//  MOSS
//

import MossClientUI
import Foundation
import MossKit

extension BaseAddMemberViewController: ChatAddMemberContactListViewDelegate {
    func didSelectedSearch() {
        beginSearch()
    }

    func shouldSelectContact(model: ChatMemberModel) -> Bool {
        return shouldSelectMember(pubkey: model.pubkey)
    }

    func didSelectedContact(model: ChatMemberModel) {
        guard !model.isDisabled else {
            return
        }
        guard !isMemberDisabled(pubkey: model.pubkey) else {
            return
        }
        bottomView.addModel(model: model)
    }

    func didUnselectedContact(model: ChatMemberModel) {
        bottomView.removeModel(model: model)
    }
}

extension BaseAddMemberViewController: ChatSelectBottomViewDelegate {
    func didUnselectedMember(model: ChatSelectBottomItem) {
        memberView.changeMemberState(pubkey: model.bottomChatId, isSelected: false)
        searchView.changeModelState(pubkey: model.bottomChatId, isSelected: false)
    }

    func didClickedDoneButton() {
        finishAddMember()
    }
}

extension BaseAddMemberViewController: MossSearchBarDelegate {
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

extension BaseAddMemberViewController: ChatMemberSearchViewDelegate {
    func getSearchModelState(pubkey: String) -> ChatMemberSearchState {
        if isMemberDisabledUnselected(pubkey: pubkey) {
            return .disabledUnselected
        }
        if isMemberDisabled(pubkey: pubkey) {
            return .disable
        }
        if bottomView.selectedModels.contains(where: { $0.bottomChatId == pubkey }) {
            return .select
        }
        return .unselect
    }

    func shouldSelectSearchModel(pubkey: String) -> Bool {
        return shouldSelectMember(pubkey: pubkey)
    }

    func searchDidCanceled() {
        endSearch()
    }

    func searchDidSelected(model searchModel: SearchUserModel) {
        let pubkey = searchModel.chatID
        guard !isMemberDisabledUnselected(pubkey: pubkey) else {
            return
        }
        guard !isMemberDisabled(pubkey: pubkey) else {
            return
        }
        let model = ChatMemberModel(
            pubkey: pubkey,
            chatId: chatId,
            chatType: contactListMode.chatType
        )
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
