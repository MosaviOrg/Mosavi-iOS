//
//  ChannelMemberPageStateStore.swift
//  MOSS
//

enum ChannelMemberFilterType: Hashable {
    /// All members; the server decides invisible member visibility by caller identity.
    case all
    /// Invisible members only; available to owner/admins only.
    case hiddenOnly
    /// Regular members only; used where owner/admin cannot be acted on, such as admins removing or blacklisting members.
    case member
    /// Non-invisible members only; used where invisible members cannot be selected, such as @member and adding admins.
    case nonHidden
}

struct ChannelMemberPageState {
    var didLoad: Bool = false
    var members: [ChannelMemberListModel] = []
    var hasMore: Bool = false
    var isLoadingMore: Bool = false
}

final class ChannelMemberPageStateStore {
    /// This Store only maintains pagination state for a single channel, and separates caches by filter type internally.
    let channelId: String
    private var states: [ChannelMemberFilterType: ChannelMemberPageState] = [:]

    init(channelId: String) {
        self.channelId = channelId
    }

    func cachedMembers(filterType: ChannelMemberFilterType) -> [ChannelMemberListModel]? {
        guard let state = states[filterType], state.didLoad else {
            return nil
        }
        return state.members
    }

    func hasMore(filterType: ChannelMemberFilterType) -> Bool {
        return states[filterType]?.hasMore ?? false
    }

    func didLoad(filterType: ChannelMemberFilterType) -> Bool {
        return states[filterType]?.didLoad == true
    }

    func reset() {
        states.removeAll()
    }

    func applyReloadResult(
        filterType: ChannelMemberFilterType,
        members: [ChannelMemberListModel],
        hasMore: Bool
    ) {
        var state = states[filterType] ?? ChannelMemberPageState()
        state.didLoad = true
        state.members = members
        state.hasMore = hasMore
        state.isLoadingMore = false
        states[filterType] = state
    }

    /// Prepare to start loadMore. Returns true only when a next page exists and nothing is loading.
    func beginLoadMore(filterType: ChannelMemberFilterType) -> Bool {
        var state = states[filterType] ?? ChannelMemberPageState()
        guard state.hasMore, !state.isLoadingMore else {
            states[filterType] = state
            return false
        }
        state.isLoadingMore = true
        states[filterType] = state
        return true
    }

    func endLoadMore(filterType: ChannelMemberFilterType) {
        guard var state = states[filterType] else { return }
        state.isLoadingMore = false
        states[filterType] = state
    }

    func applyLoadMoreResult(
        filterType: ChannelMemberFilterType,
        newMembers: [ChannelMemberListModel],
        hasMore: Bool
    ) -> [ChannelMemberListModel] {
        var state = states[filterType] ?? ChannelMemberPageState()
        var merged = state.members
        if !newMembers.isEmpty {
            var existingPubkeys = Set(merged.map(\.pubkey))
            for member in newMembers where !existingPubkeys.contains(member.pubkey) {
                merged.append(member)
                existingPubkeys.insert(member.pubkey)
            }
        }
        state.didLoad = true
        state.members = merged
        state.hasMore = hasMore
        state.isLoadingMore = false
        states[filterType] = state
        return merged
    }
}
