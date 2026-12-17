//
//  ChannelMemberRemoteDataProvider.swift
//  MOSS
//

import Foundation

/// Remote paginated data source: fetches the channel member list through the member-list API
final class ChannelMemberRemoteDataProvider: ChannelMemberPageableDataProvider {
    let channelId: String
    let pageStateStore: ChannelMemberPageStateStore
    private let pageLimit: Int
    private var pagingStateByFilter: [ChannelMemberFilterType: PagingState] = [:]

    init(channelId: String, pageLimit: Int = 50) {
        self.channelId = channelId
        self.pageStateStore = ChannelMemberPageStateStore(channelId: channelId)
        self.pageLimit = pageLimit
    }

    func loadMembers() async throws -> [ChannelMemberListModel] {
        let page = try await loadFirstPage(filterType: .all)
        return page.members
    }

    func loadFirstPage(filterType: ChannelMemberFilterType) async throws -> ChannelMemberListPage {
        let page = try await requestPage(
            filterType: filterType,
            cursor: nil
        )
        pagingStateByFilter[filterType] = PagingState(
            nextCursor: page.nextCursor,
            hasMore: page.hasMore
        )
        return page
    }

    func loadMore(filterType: ChannelMemberFilterType) async throws -> ChannelMemberListPage {
        let state = pagingStateByFilter[filterType] ?? PagingState(nextCursor: nil, hasMore: true)
        guard state.hasMore else {
            return ChannelMemberListPage(members: [], hasMore: false, nextCursor: state.nextCursor)
        }
        let page = try await requestPage(
            filterType: filterType,
            cursor: state.nextCursor
        )
        pagingStateByFilter[filterType] = PagingState(
            nextCursor: page.nextCursor,
            hasMore: page.hasMore
        )
        return page
    }
}

private extension ChannelMemberRemoteDataProvider {
    struct PagingState {
        let nextCursor: String?
        let hasMore: Bool
    }

    func requestPage(
        filterType: ChannelMemberFilterType,
        cursor: String?
    ) async throws -> ChannelMemberListPage {
        guard let channelService else {
            return ChannelMemberListPage(members: [], hasMore: false, nextCursor: nil)
        }
        var params = requestParams(
            filterType: filterType,
            cursor: cursor
        )
        if cursor?.isEmpty == true {
            params.cursor = nil
        }
        let response = try await channelService.listChannelMembers(
            channelId: channelId,
            params: params
        )
        let members = response.memberList.map { ChannelMemberListModel(apiMember: $0) }
        return ChannelMemberListPage(
            members: members,
            hasMore: response.hasMore,
            nextCursor: response.nextCursor
        )
    }

    func requestParams(
        filterType: ChannelMemberFilterType,
        cursor: String?
    ) -> ChannelMemberListRequestParams {
        switch filterType {
        case .all:
            return .init(
                role: .all,
                cursor: cursor,
                limit: pageLimit
            )
        case .hiddenOnly:
            return .init(
                role: .member,
                mode: .hiddenOnly,
                cursor: cursor,
                limit: pageLimit
            )
        case .member:
            return .init(
                role: .member,
                cursor: cursor,
                limit: pageLimit
            )
        case .nonHidden:
            return .init(
                role: .all,
                mode: .nonHidden,
                cursor: cursor,
                limit: pageLimit
            )
        }
    }
}
