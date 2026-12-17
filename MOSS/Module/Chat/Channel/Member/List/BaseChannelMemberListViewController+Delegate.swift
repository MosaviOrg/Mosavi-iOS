//
//  BaseChannelMemberListViewController+Delegate.swift
//  MOSS
//

import MossClientUI
import MossKit

extension BaseChannelMemberListViewController: ChannelMemberListViewDelegate {
    func memberListViewDidReachBottom(_ view: ChannelMemberListView) {
        loadMoreIfNeeded()
    }

    func memberListViewDidSelectMentionAll(_ view: ChannelMemberListView) {
        didSelectMentionAll()
    }

    func memberListView(_ view: ChannelMemberListView, didSelect member: ChannelMemberListModel) {
        didSelectMember(pubkey: member.pubkey)
    }
}

extension BaseChannelMemberListViewController: ChatMemberSearchViewDelegate {
    func getSearchModelState(pubkey: String) -> ChatMemberSearchState {
        return searchModelState(pubkey: pubkey)
    }

    func searchDidCanceled() {
        endSearch()
    }

    func searchDidSelected(model searchModel: SearchUserModel) {
        didSelectMember(pubkey: searchModel.chatID)
    }
}

extension BaseChannelMemberListViewController: MossSearchBarDelegate {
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
