//
//  ChatMsgFetcher+Data.swift
//  MOSS
//

import MossClientDB

extension ChatMsgFetcher {

    /// Initializes data
    public func initData() {
        Task {
            await initAsync()
        }
    }

    /// Pull down to load more history messages
    public func loadmore() {
        Task {
            await loadmoreAsync()
        }
    }

    /// Swipe up to load more new messages
    public func pullmore() {
        Task {
            await pullmoreAsync()
        }
    }

    func initAsync() async {
        if checkLoading() || checkPulling() {
            return
        }
        var msgs: [MessageEntity] = []
        switch self.chatType {
        case .dm:
            msgs = await self.initDmData()
        case .channel:
            msgs = await self.initChannelData()
        case .group:
            msgs = await self.initGmData()
        case .team:
            msgs = await self.initTeamData()
        }
        // Fill in the history messages of that second when the whole page falls within the same second.
        let completedResult = completeMessagesWithSameCreatedAt(
            msgs,
            limit: Self.InitMessageCount,
            direction: .older
        )
        msgs = completedResult.msgs
        if let nextCreatedAt = completedResult.nextCreatedAt {
            _until = nextCreatedAt
        }
        delegate?.didInitMessages(entities: msgs)

        loading = false
        pulling = false

        switch self.chatType {
        case .dm, .group:
            // Prepare the next page of data
            prepareNextPageMsgs(until: _until, limit: Self.LoadMoreMessageLimit)
        case .channel, .team:
            break
        }
    }

    /// Pull down to load more history messages, fetched by until, sorted by createdAt descending
    func loadmoreAsync() async {
        // Stop if already loading or there are no more history messages
        if checkLoading() || reachEnd {
            return
        }

        let limit = Self.LoadMoreMessageLimit
        var msgs: [MessageEntity] = []
        switch chatType {
        case .dm:
            msgs = await loadmoreDm(until: _until, limit: limit)
        case .channel:
            msgs = await loadmoreChannel(until: _until, limit: limit)
        case .group:
            msgs = await loadmoreGroup(until: _until, limit: limit)
        case .team:
            msgs = await loadmoreTeam(until: _until, limit: limit)
        }
        // The end state is determined by the page size before completion.
        let fetchedMsgsCount = msgs.count
        // Fill in the history messages of that second when the whole page falls within the same second.
        let completedResult = completeMessagesWithSameCreatedAt(
            msgs,
            limit: limit,
            direction: .older
        )
        msgs = completedResult.msgs
        if let nextCreatedAt = completedResult.nextCreatedAt {
            _until = nextCreatedAt
        }
        // If there are no more messages, mark as reached the bottom (oldest)
        if fetchedMsgsCount < limit {
            reachEnd = true
        }

        delegate?.didLoadMoreMessages(entities: msgs)

        loading = false

        switch self.chatType {
        case .dm, .group:
            // Prepare the next page of data
            prepareNextPageMsgs(until: _until, limit: limit)
        case .channel, .team:
            break
        }
    }

    /// Swipe up to load more new messages, fetched by since
    func pullmoreAsync() async {
        guard let _since else {
            reachTop = true
            return
        }
        if checkPulling() || reachTop {
            return
        }

        let limit = Self.LoadMoreMessageLimit

        // Sorted by createdAt ascending
        // Query the base page and fill in the new messages of that second when the whole page falls within the same second.
        let msgs: [MessageEntity] = messageOpr.listWith(
            chatId: chatId,
            limit: limit,
            since: _since,
            deletedMsgAt: deletedMsgAt
        )
        let completedResult = completeMessagesWithSameCreatedAt(
            msgs,
            limit: limit,
            direction: .newer
        )
        // Update since
        if let nextCreatedAt = completedResult.nextCreatedAt {
            self._since = nextCreatedAt
        }
        // If there are no more messages, mark as reached the top (newest)
        reachTop = msgs.count < limit

        delegate?.didPullMoreMessages(entities: completedResult.msgs)

        pulling = false
    }
}
