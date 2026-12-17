//
//  ChatMemberSearchView+Data.swift
//  MOSS
//

import MossClientDB
import MossKit
import MJRefresh

extension ChatMemberSearchView {

    public func clearSearch() {
        searchThrottler.cancel()
        resetRemoteSearchPagination()
        searchText = nil
        searchModels.removeAll()
        reloadData()
    }

    public func beginSearch(text: String?) {
        guard let text, !isEmptyString(text) else {
            clearSearch()
            return
        }

        switch config.mode {
        case .channelMemberList,
             .channelNonHidden,
             .channelBlockAdd,
             .channelRemove,
             .channelAdmin,
             .channelBlockList,
             .channelBlockRemove:
            scheduleRemoteChannelSearch(text: text)
        default:
            performSearch(text: text)
        }
    }

    private func scheduleRemoteChannelSearch(text: String) {
        guard searchText != text else {
            return
        }
        // Throttle the API search to avoid frequent remote requests while typing.
        searchThrottler.throttle { [weak self] in
            guard let self else {
                return
            }
            guard self.searchText != text else {
                return
            }
            self.performRemoteChannelSearch(text: text)
        }
    }

    private func performSearch(text: String) {
        resetRemoteSearchPagination()
        searchText = text
        reloadData()
        requestSearchModels(text: text)
    }

    // MARK: - Search Dispatch

    func requestSearchModels(text: String) {
        switch config.mode {
        case .contact:
            searchContactModels(text: text)
        case .groupRemove, .groupMemberList, .groupCall, .groupAdmin:
            searchGroupMemberModels(text: text)
        default:
            break
        }
    }

    // MARK: - Contact

    private func searchContactModels(text: String) {
        manager.searchContact(text: text) { [weak self] models in
            guard let self else { return }
            self.updateSearchModels(models, for: text)
        }
    }

    // MARK: - Group

    private func searchGroupMemberModels(text: String) {
        guard let groupId = config.chatId else {
            return
        }
        manager.searchGroupMember(groupId: groupId, text: text) { [weak self] models in
            guard let self else { return }
            let filteredModels = self.filteredGroupMemberModels(models, groupId: groupId)
            self.updateSearchModels(filteredModels, for: text)
        }
    }

    private func filteredGroupMemberModels(
        _ models: [SearchUserModel],
        groupId: String
    ) -> [SearchUserModel] {
        let selfPubkey = AccountServiceInstance()?.loginPubkey
        switch config.mode {
        case .groupRemove:
            let selfMemberEntity = GroupMemberOpr.shared.findSelf(groupId: groupId)
            switch selfMemberEntity?.role {
            case .owner:
                // The group owner can remove any member except themselves.
                return models.filter { $0.chatID != selfPubkey }
            case .admin:
                // Group admins cannot remove the group owner or other admins.
                return models.filter { model in
                    let pubkey = model.chatID
                    let isOwner = GroupMemberOpr.shared.isOwner(groupId: groupId, pubkey: pubkey)
                    let isAdmin = GroupMemberOpr.shared.isAdmin(groupId: groupId, pubkey: pubkey)
                    return !isOwner && !isAdmin
                }
            default:
                return models
            }
        case .groupAdmin:
            // The group admin selection page does not show the current user.
            return models.filter { $0.chatID != selfPubkey }
        default:
            return models
        }
    }

    // MARK: - Update

    private func updateSearchModels(_ models: [SearchUserModel], for text: String) {
        guard searchText == text else {
            return
        }
        searchModels = prepareSearchModels(models)
        reloadData()
    }

    func prepareSearchModels(_ models: [SearchUserModel]) -> [SearchUserModel] {
        models.forEach { model in
            let state = delegate?.getSearchModelState(pubkey: model.chatID)
            model.multiSelectState = state?.toMultiSelectState ?? .unselect
        }
        return models
    }

    func resetRemoteSearchPagination() {
        loadMoreSearchGate.reset()
        remoteSearchPage = 1
        tableView.mj_footer?.endRefreshing()
        tableView.mj_footer = nil
    }

    func endFooterLoadMore(hasMore: Bool) {
        tableView.mj_footer?.endRefreshing()
        if hasMore {
            tableView.mj_footer?.resetNoMoreData()
            if tableView.mj_footer == nil {
                tableView.mj_footer = loadFooter
            }
        } else {
            tableView.mj_footer?.endRefreshingWithNoMoreData()
            tableView.mj_footer = nil
        }
    }
}
