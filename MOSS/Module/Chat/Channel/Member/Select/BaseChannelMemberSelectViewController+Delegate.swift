//
//  BaseChannelMemberSelectViewController+Delegate.swift
//  MOSS
//

import MossClientUI
import MossKit

extension BaseChannelMemberSelectViewController: ChannelMemberListViewDelegate {
    func memberListViewDidReachBottom(_ view: ChannelMemberListView) {
        loadMoreIfNeeded()
    }

    func memberListView(_ view: ChannelMemberListView, didSelect member: ChannelMemberListModel) {
        toggleSelectedMember(pubkey: member.pubkey, model: member.makeChatMemberModel())
    }

    func memberListView(_ view: ChannelMemberListView, stateFor member: ChannelMemberListModel) -> ChatMemberModel.State {
        return selectionState(for: member)
    }
}

extension BaseChannelMemberSelectViewController: ChatSelectBottomViewDelegate {
    func didUnselectedMember(model: ChatSelectBottomItem) {
        selectedPubkeys.remove(model.bottomChatId)
        searchView.changeModelState(pubkey: model.bottomChatId, isSelected: false)
        memberListView.refreshSelectionState()
    }

    func didClickedDoneButton() {
        finishButtonAction()
    }
}

extension BaseChannelMemberSelectViewController: ChatMemberSearchViewDelegate {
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
        toggleSelectedMember(
            pubkey: searchModel.chatID,
            model: searchModel
        )
    }

    func searchDidUnselected(pubkey: String) {
        selectedPubkeys.remove(pubkey)
        bottomView.removeModel(pubkey: pubkey)
        memberListView.refreshSelectionState()
    }
}

extension BaseChannelMemberSelectViewController: MossSearchBarDelegate {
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

private extension BaseChannelMemberSelectViewController {
    func toggleSelectedMember(pubkey: String, model: ChatSelectBottomItem) {
        if selectedPubkeys.contains(pubkey) {
            selectedPubkeys.remove(pubkey)
            bottomView.removeModel(pubkey: pubkey)
        } else {
            guard shouldSelectMember(pubkey: pubkey) else {
                return
            }
            selectedPubkeys.insert(pubkey)
            bottomView.addModel(model: model)
        }
        memberListView.refreshSelectionState()
    }
}
