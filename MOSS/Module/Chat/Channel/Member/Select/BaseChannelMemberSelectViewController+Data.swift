//
//  BaseChannelMemberSelectViewController+Data.swift
//  MOSS
//

import MossClientUI

extension BaseChannelMemberSelectViewController {
    var pageableProvider: ChannelMemberPageableDataProvider? {
        return dataProvider as? ChannelMemberPageableDataProvider
    }

    var pageStateStore: ChannelMemberPageStateStore? {
        return pageableProvider?.pageStateStore
    }

    func reloadData() {
        let requestFilterType = selectedFilterType
        Task { [weak self] in
            guard let self else { return }
            do {
                let page: ChannelMemberListPage
                if let pageableProvider = self.pageableProvider {
                    page = try await pageableProvider.loadFirstPage(filterType: requestFilterType)
                } else {
                    let members = try await self.dataProvider.loadMembers()
                    page = ChannelMemberListPage(
                        members: members,
                        hasMore: false,
                        nextCursor: nil
                    )
                }
                guard !Task.isCancelled else { return }
                await MainActor.run {
                    self.applyLoadedPage(page, filterType: requestFilterType)
                }
            } catch {
                ChatELog("BaseChannelMemberSelect reloadData error, channelId: \(self.channelId), error: \(error)")
                // Uses the remote data source by default; subclasses override per scenario when an error needs to be shown
                await MainActor.run {
                    self.endFooterLoadMoreIfNeeded(filterType: requestFilterType)
                }
            }
        }
    }

    func loadMoreIfNeeded() {
        let filterType = selectedFilterType
        guard let pageableProvider = pageableProvider else {
            memberListView.endFooterLoadMore(hasMore: false)
            return
        }
        guard pageStateStore?.beginLoadMore(filterType: filterType) == true else {
            let hasMore = pageStateStore?.hasMore(filterType: filterType) ?? false
            memberListView.endFooterLoadMore(hasMore: hasMore)
            return
        }
        Task { [weak self] in
            guard let self else { return }
            do {
                let page = try await pageableProvider.loadMore(filterType: filterType)
                await MainActor.run {
                    guard !Task.isCancelled else {
                        self.pageStateStore?.endLoadMore(filterType: filterType)
                        return
                    }
                    self.applyLoadedPage(page, filterType: filterType, appending: true)
                }
            } catch {
                ChatELog(
                    "BaseChannelMemberSelect loadMore error, channelId: \(self.channelId), filterType: \(filterType), error: \(error)"
                )
                await MainActor.run {
                    self.endFooterLoadMoreIfNeeded(filterType: filterType)
                    self.pageStateStore?.endLoadMore(filterType: filterType)
                }
            }
        }
    }

    func rebuildSections() {
        let displayMembers = membersForDisplay(from: loadedMembers)
        let ownerMembers = displayMembers.filter { $0.role == .owner }
        let adminMembers = displayMembers.filter { $0.role == .admin }
        let normalMembers = displayMembers.filter { $0.role == .member }
        displaySections = [
            .init(title: "channel_profile_member_list_owner_section_header".localized, members: ownerMembers),
            .init(title: "channel_profile_member_list_admin_section_header".localized, members: adminMembers),
            .init(title: "channel_profile_member_avatars_label".localized, members: normalMembers)
        ].filter { !$0.members.isEmpty }
    }

    func selectedPubkeysForResult() -> [String] {
        return bottomView.selectedModels
            .map(\.bottomChatId)
    }

    func reloadBottomSelectedModels() {
        let orderedPubkeys = selectedPubkeysForResult()
        selectedPubkeys = Set(orderedPubkeys)
        let selectedModels: [ChatSelectBottomItem] = orderedPubkeys.map { pubkey in
            return ChannelChatMemberModel(pubkey: pubkey, channelId: channelId)
        }
        bottomView.selectedModels = selectedModels
        memberListView.refreshSelectionState()
    }
}

private extension BaseChannelMemberSelectViewController {
    func applyLoadedPage(
        _ page: ChannelMemberListPage,
        filterType: ChannelMemberFilterType,
        appending: Bool = false
    ) {
        let members: [ChannelMemberListModel]
        if appending {
            members = pageStateStore?.applyLoadMoreResult(
                filterType: filterType,
                newMembers: page.members,
                hasMore: page.hasMore
            ) ?? []
        } else {
            pageStateStore?.applyReloadResult(
                filterType: filterType,
                members: page.members,
                hasMore: page.hasMore
            )
            members = page.members
        }
        guard selectedFilterType == filterType else {
            return
        }
        loadedMembers = members
        rebuildSections()
        memberListView.updateSections(displaySections)
        memberListView.endFooterLoadMore(hasMore: page.hasMore)
        reloadBottomSelectedModels()
        refreshEmptyView()
    }

    func endFooterLoadMoreIfNeeded(filterType: ChannelMemberFilterType) {
        guard selectedFilterType == filterType else {
            return
        }
        let hasMore = pageStateStore?.hasMore(
            filterType: filterType
        ) ?? false
        memberListView.endFooterLoadMore(hasMore: hasMore)
    }

    func refreshEmptyView() {
        if displaySections.isEmpty {
            memberListView.addEmptyView(emptyImage: .defaultData, emptyText: emptyText)
        } else {
            memberListView.removeEmptyView()
        }
    }
}
