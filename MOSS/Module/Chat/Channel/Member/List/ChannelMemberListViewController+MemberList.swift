//
//  ChannelMemberListViewController+MemberList.swift
//  MOSS
//

import MossClientUI
import SnapKit

extension ChannelMemberListViewController {
    // MARK: - Filter

    func applyMemberFilter(type: ChannelMemberFilterType) {
        guard selectedFilterType != type else {
            return
        }
        selectedFilterType = type
        updateVisibleMemberListView()

        guard pageStateStore?.didLoad(filterType: type) == true else {
            reloadData()
            return
        }
        if let cachedMembers = pageStateStore?.cachedMembers(filterType: type) {
            loadedMembers = cachedMembers
            displaySections = buildDisplaySections(
                members: cachedMembers,
                filterType: type
            )
            refreshAnonymousEmptyView()
        }
        let hasMore = pageStateStore?.hasMore(filterType: type) ?? false
        memberListView(for: type).endFooterLoadMore(hasMore: hasMore)
    }

    func refreshAnonymousEmptyView() {
        guard shouldShowFilterTab else {
            return
        }
        let hiddenListView = memberListView(for: .hiddenOnly)
        let shouldShow = selectedFilterType == .hiddenOnly && displaySections.isEmpty
        if shouldShow {
            hiddenListView.addEmptyView(emptyImage: .defaultData, emptyText: "channel_profile_member_list_invisible_empty".localized)
        } else {
            hiddenListView.removeEmptyView()
        }
    }

    // MARK: - Data

    func reloadDataClearingCache() {
        reloadTasksByFilter.values.forEach { $0.cancel() }
        reloadTasksByFilter.removeAll()
        pageStateStore?.reset()

        loadedMembers = []
        displaySections = []
        memberListFilterTypes.forEach { filterType in
            resetMemberListView(memberListView(for: filterType))
        }

        reloadData()
    }

    func applyLoadedMemberListPage(
        _ page: ChannelMemberListPage,
        filterType: ChannelMemberFilterType,
        appending: Bool = false
    ) {
        let members = cacheLoadedPage(
            page,
            filterType: filterType,
            appending: appending
        )

        let targetSections = buildDisplaySections(
            members: members,
            filterType: filterType
        )
        let targetListView = memberListView(for: filterType)
        targetListView.updateSections(targetSections)
        targetListView.endFooterLoadMore(hasMore: page.hasMore)

        guard selectedFilterType == filterType else {
            return
        }
        loadedMembers = members
        displaySections = targetSections
        refreshAnonymousEmptyView()
    }

    func endMemberListFooterLoadMoreIfNeeded(filterType: ChannelMemberFilterType) {
        let hasMore = pageStateStore?.hasMore(filterType: filterType) ?? false
        memberListView(for: filterType).endFooterLoadMore(hasMore: hasMore)
    }

    // MARK: - List View

    func setupMemberListViews() {
        memberListFilterTypes.forEach { filterType in
            let listView = memberListView(for: filterType)
            guard listView.superview == nil else {
                return
            }
            view.addSubview(listView)
        }
        updateVisibleMemberListView()
    }

    func updateMemberListConstraints() {
        memberListFilterTypes.forEach { filterType in
            memberListView(for: filterType).snp.remakeConstraints { make in
                make.top.equalTo(memberListTopAnchorView.snp.bottom)
                make.left.right.equalToSuperview()
                make.bottom.equalTo(memberListBottomAnchorItem)
            }
        }
    }

    var memberListFilterTypes: [ChannelMemberFilterType] {
        return shouldShowFilterTab ? [.all, .hiddenOnly] : [.all]
    }

    func memberListView(for filterType: ChannelMemberFilterType) -> ChannelMemberListView {
        if let listView = memberListViewsByFilter[filterType] {
            return listView
        }
        let listView = ChannelMemberListView()
        listView.mode = .browse
        listView.delegate = self
        memberListViewsByFilter[filterType] = listView
        return listView
    }

    func updateVisibleMemberListView() {
        let visibleTypes = Set(memberListFilterTypes)
        memberListViewsByFilter.forEach { filterType, listView in
            listView.isHidden = !visibleTypes.contains(filterType) || filterType != selectedFilterType
        }
    }

    func resetMemberListView(_ listView: ChannelMemberListView) {
        listView.removeEmptyView()
        listView.updateSections([])
        listView.endFooterLoadMore(hasMore: false)
    }
}
