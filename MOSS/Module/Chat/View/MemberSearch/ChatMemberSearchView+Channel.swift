//
//  ChatMemberSearchView+Channel.swift
//  MOSS
//

import MossClientDB
import MossKit

extension ChatMemberSearchView {

    func performRemoteChannelSearch(text: String) {
        resetRemoteSearchPagination()
        searchText = text
        reloadData()
        requestRemoteSearchModels(
            text: text,
            page: 1,
            isLoadMore: false
        )
    }

    func requestRemoteSearchModels(
        text: String,
        page: Int,
        isLoadMore: Bool
    ) {
        switch config.mode {
        case .channelMemberList, .channelNonHidden, .channelBlockAdd, .channelRemove, .channelAdmin:
            searchChannelMemberModels(
                text: text,
                page: page,
                isLoadMore: isLoadMore
            )
        case .channelBlockList, .channelBlockRemove:
            searchChannelBlockModels(
                text: text,
                page: page,
                isLoadMore: isLoadMore
            )
        default:
            tableView.mj_footer?.endRefreshing()
        }
    }

    // MARK: - Load More

    func loadMoreSearchModelsIfNeeded() {
        guard let searchText, !isEmptyString(searchText) else {
            tableView.mj_footer?.endRefreshing()
            return
        }
        guard tableView.mj_footer != nil else {
            return
        }
        guard loadMoreSearchGate.tryPass() else {
            tableView.mj_footer?.endRefreshing()
            return
        }
        requestRemoteSearchModels(
            text: searchText,
            page: remoteSearchPage + 1,
            isLoadMore: true
        )
    }

    // MARK: - Search Request

    private func searchChannelMemberModels(
        text: String,
        page: Int,
        isLoadMore: Bool
    ) {
        guard let channelId = config.chatId else {
            endFooterLoadMore(hasMore: false)
            return
        }
        Task { [weak self] in
            guard let self else { return }
            let pageResult = await self.manager.searchChannelMemberPage(
                channelId: channelId,
                text: text,
                page: page,
                mode: self.channelMemberSearchMode
            )
            await MainActor.run {
                let filteredModels = self.filteredChannelMemberModels(
                    pageResult.models,
                    channelId: channelId
                )
                self.updateSearchPage(
                    SearchManager.SearchChannelUserPageResult(
                        page: pageResult.page,
                        hasMore: pageResult.hasMore,
                        models: filteredModels
                    ),
                    for: text,
                    isLoadMore: isLoadMore
                )
            }
        }
    }

    private func searchChannelBlockModels(
        text: String,
        page: Int,
        isLoadMore: Bool
    ) {
        guard let channelId = config.chatId else {
            endFooterLoadMore(hasMore: false)
            return
        }
        Task { [weak self] in
            guard let self else { return }
            let pageResult = await self.manager.searchChannelBlacklistPage(
                channelId: channelId,
                text: text,
                page: page
            )
            await MainActor.run {
                self.updateSearchPage(pageResult, for: text, isLoadMore: isLoadMore)
            }
        }
    }

    private var channelMemberSearchMode: SearchChannelMemberMode? {
        switch config.mode {
        case .channelNonHidden, .channelAdmin:
            return .nonHidden
        default:
            return nil
        }
    }

    // MARK: - Filter

    private func filteredChannelMemberModels(
        _ models: [SearchUserModel],
        channelId: String
    ) -> [SearchUserModel] {
        let selfPubkey = AccountServiceInstance()?.loginPubkey
        switch config.mode {
        case .channelNonHidden:
            // Hide the current user in scenarios such as @-mentioning members and channel owner transfer.
            return models.filter { $0.chatID != selfPubkey }
        case .channelBlockAdd, .channelRemove:
            let selfMemberEntity = ChannelMemberOpr.shared.findSelf(channelId: channelId)
            switch selfMemberEntity?.role {
            case .owner:
                // The channel owner can act on admins and regular members (excluding themselves).
                return models.filter {
                    $0.chatID != selfPubkey && $0.channelMemberRole != .owner
                }
            case .admin:
                // Channel admins can only act on regular members.
                return models.filter {
                    $0.chatID != selfPubkey && $0.channelMemberRole == .member
                }
            default:
                return []
            }
        case .channelAdmin:
            // The channel admin selection page does not show the channel owner.
            return models.filter {
                $0.chatID != selfPubkey && $0.channelMemberRole != .owner
            }
        default:
            return models
        }
    }

    // MARK: - Update

    private func updateSearchPage(
        _ pageResult: SearchManager.SearchChannelUserPageResult,
        for text: String,
        isLoadMore: Bool
    ) {
        guard searchText == text else {
            return
        }
        let models = prepareSearchModels(pageResult.models)
        if isLoadMore {
            appendSearchModels(models)
        } else {
            searchModels = models
        }
        remoteSearchPage = pageResult.page
        reloadData()
        endFooterLoadMore(hasMore: pageResult.hasMore)
    }

    private func appendSearchModels(_ models: [SearchUserModel]) {
        let existingPubkeys = Set(searchModels.map { $0.chatID })
        let newModels = models.filter { !existingPubkeys.contains($0.chatID) }
        searchModels.append(contentsOf: newModels)
    }
}
