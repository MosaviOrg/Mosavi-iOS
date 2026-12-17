//
//  BaseChannelMemberListViewController+Data.swift
//  MOSS
//

import Foundation
import MossKit

extension BaseChannelMemberListViewController {
    var pageableProvider: ChannelMemberPageableDataProvider? {
        return dataProvider as? ChannelMemberPageableDataProvider
    }

    var pageStateStore: ChannelMemberPageStateStore? {
        return pageableProvider?.pageStateStore
    }

    func rebuildSectionsImpl() {
        displaySections = buildDisplaySections(
            members: loadedMembers,
            filterType: selectedFilterType
        )
    }

    func buildDisplaySections(
        members: [ChannelMemberListModel],
        filterType: ChannelMemberFilterType
    ) -> [ChannelMemberListSection] {
        let filteredMembers = members.filter { member in
            if filterType == .hiddenOnly, !member.isAnonymous {
                return false
            }
            return true
        }
        let displayMembers = membersForDisplay(from: filteredMembers)
        let ownerMembers = displayMembers.filter { $0.role == .owner }
        let adminMembers = displayMembers.filter { $0.role == .admin }
        let normalMembers = displayMembers.filter { $0.role == .member }
        return [
            .init(title: "channel_profile_member_list_owner_section_header".localized, members: ownerMembers),
            .init(title: "channel_profile_member_list_admin_section_header".localized, members: adminMembers),
            .init(title: "channel_profile_member_avatars_label".localized, members: normalMembers)
        ].filter { !$0.members.isEmpty }
    }
}

// MARK: - Shared Page Loading

extension BaseChannelMemberListViewController {

    func reloadMemberPageIfNeeded(
        filterType: ChannelMemberFilterType,
        applyPage: @escaping (_ page: ChannelMemberListPage, _ filterType: ChannelMemberFilterType) -> Void,
        endFooter: @escaping (_ filterType: ChannelMemberFilterType) -> Void
    ) {
        guard reloadTasksByFilter[filterType] == nil else {
            return
        }
        let task = Task { [weak self] in
            guard let self else { return }
            do {
                let page: ChannelMemberListPage
                if let pageableProvider = self.pageableProvider {
                    page = try await pageableProvider.loadFirstPage(
                        filterType: filterType
                    )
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
                    applyPage(page, filterType)
                    self.reloadTasksByFilter[filterType] = nil
                }
            } catch {
                ChatELog(
                    "\(type(of: self)) reloadData error, channelId: \(self.channelId), filterType: \(filterType), error: \(error)"
                )
                await MainActor.run {
                    endFooter(filterType)
                    self.reloadTasksByFilter[filterType] = nil
                }
            }
        }
        reloadTasksByFilter[filterType] = task
    }

    func loadMoreMemberPageIfNeeded(
        filterType: ChannelMemberFilterType,
        applyPage: @escaping (_ page: ChannelMemberListPage, _ filterType: ChannelMemberFilterType) -> Void,
        endFooter: @escaping (_ filterType: ChannelMemberFilterType) -> Void
    ) {
        guard let pageableProvider = pageableProvider else {
            endFooter(filterType)
            return
        }
        guard pageStateStore?.beginLoadMore(filterType: filterType) == true else {
            endFooter(filterType)
            return
        }
        Task { [weak self] in
            guard let self else { return }
            do {
                let page = try await pageableProvider.loadMore(
                    filterType: filterType
                )
                await MainActor.run {
                    guard !Task.isCancelled else {
                        self.pageStateStore?.endLoadMore(filterType: filterType)
                        return
                    }
                    applyPage(page, filterType)
                }
            } catch {
                ChatELog(
                    "\(type(of: self)) loadMore error, channelId: \(self.channelId), filterType: \(filterType), error: \(error)"
                )
                await MainActor.run {
                    endFooter(filterType)
                    self.pageStateStore?.endLoadMore(filterType: filterType)
                }
            }
        }
    }

    func cacheLoadedPage(
        _ page: ChannelMemberListPage,
        filterType: ChannelMemberFilterType,
        appending: Bool = false
    ) -> [ChannelMemberListModel] {
        if appending {
            return pageStateStore?.applyLoadMoreResult(
                filterType: filterType,
                newMembers: page.members,
                hasMore: page.hasMore
            ) ?? []
        }
        pageStateStore?.applyReloadResult(
            filterType: filterType,
            members: page.members,
            hasMore: page.hasMore
        )
        return page.members
    }

    func applyLoadedPage(
        _ page: ChannelMemberListPage,
        filterType: ChannelMemberFilterType,
        appending: Bool = false
    ) {
        let members = cacheLoadedPage(
            page,
            filterType: filterType,
            appending: appending
        )
        guard selectedFilterType == filterType else {
            return
        }
        loadedMembers = members
        rebuildSections()
        memberListView.updateSections(displaySections)
        memberListView.endFooterLoadMore(hasMore: page.hasMore)
    }

    func endFooterLoadMoreIfNeeded(filterType: ChannelMemberFilterType) {
        guard selectedFilterType == filterType else {
            return
        }
        let hasMore = pageStateStore?.hasMore(filterType: filterType) ?? false
        memberListView.endFooterLoadMore(hasMore: hasMore)
    }
}
