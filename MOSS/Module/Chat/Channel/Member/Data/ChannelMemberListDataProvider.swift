//
//  ChannelMemberListDataProvider.swift
//  MOSS
//

import Foundation
import MossKit

struct ChannelMemberListPage {
    let members: [ChannelMemberListModel]
    let hasMore: Bool
    let nextCursor: String?
}

/// Data provider protocol for the channel member list.
///
/// Data abstraction for pages such as member list, member selection, and blacklist; concrete implementations can come from the member API,
/// the blacklist API, or other channel member related data sources.
protocol ChannelMemberListDataProvider {
    var channelId: String { get }
    func loadMembers() async throws -> [ChannelMemberListModel]
}

/// Data provider protocol for paginated channel members (used by the member list page)
protocol ChannelMemberPageableDataProvider: ChannelMemberListDataProvider {
    var pageStateStore: ChannelMemberPageStateStore { get }
    func loadFirstPage(filterType: ChannelMemberFilterType) async throws -> ChannelMemberListPage
    func loadMore(filterType: ChannelMemberFilterType) async throws -> ChannelMemberListPage
}
