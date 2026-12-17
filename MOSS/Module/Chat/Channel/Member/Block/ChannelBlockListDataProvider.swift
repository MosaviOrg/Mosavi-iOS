//
//  ChannelBlockListDataProvider.swift
//  MOSS
//

/// Channel blacklist list data source.
final class ChannelBlockListDataProvider: ChannelMemberPageableDataProvider {
    let channelId: String
    let pageStateStore: ChannelMemberPageStateStore
    private let pageLimit: Int
    private var nextCursor: String?
    private var hasMore: Bool = true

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
        let page = try await requestPage(cursor: nil)
        nextCursor = page.nextCursor
        hasMore = page.hasMore
        return page
    }

    func loadMore(filterType: ChannelMemberFilterType) async throws -> ChannelMemberListPage {
        guard hasMore else {
            return ChannelMemberListPage(members: [], hasMore: false, nextCursor: nextCursor)
        }
        let page = try await requestPage(cursor: nextCursor)
        nextCursor = page.nextCursor
        hasMore = page.hasMore
        return page
    }
}

private extension ChannelBlockListDataProvider {
    func requestPage(cursor: String?) async throws -> ChannelMemberListPage {
        guard let channelService else {
            return ChannelMemberListPage(members: [], hasMore: false, nextCursor: nil)
        }
        let params = ChannelBlacklistListRequestParams(
            cursor: cursor,
            limit: pageLimit
        )
        let response = try await channelService.listBlacklist(
            channelId: channelId,
            params: params
        )
        let members = response.list.map {
            ChannelMemberListModel(blacklistUser: $0, channelId: channelId)
        }
        return ChannelMemberListPage(
            members: members,
            hasMore: response.hasMore,
            nextCursor: response.nextCursor
        )
    }
}
