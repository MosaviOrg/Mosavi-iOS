//
//  MessageManager+Delegate.swift
//  MOSS
//

import MossClientDB
import MossKit
import MossNostrKit

extension MessageManager: ChatMsgFetcherDelegate {

    func didUpdateReadEnd() {
        // With the list inverted, the history load-more is closed here
        vc?.enableMessageLoadMore(enable: fetcher.reachEnd == false)
    }

    func didInitMessages(entities: [MessageEntity]) {
        ChatILog("MessageManager didInitMessages entities count: \(entities.count)")
        initMessages(entities: entities)
    }

    func didLoadMoreMessages(entities: [MessageEntity]) {
        ChatILog("MessageManager didLoadMoreMessages entities count: \(entities.count)")
        loadMoreMessages(entities: entities)
    }

    func didPullMoreMessages(entities: [MessageEntity]) {
        ChatILog("MessageManager didPullMoreMessages entities count: \(entities.count)")
        pullMoreMessages(entities: entities)
    }

    func didReceiveNewMessages(entities: [MessageEntity]) {
        ChatILog("MessageManager didReceiveNewMessages entities count: \(entities.count)")
        guard !entities.isEmpty else {
            return
        }
        if entities.count == 1 {
            didReceiveNewMessage(entity: entities[0])
        } else {
            // Update last read time
            chatOperator.unHide(id: chatId)
            addMessages(entities: entities)
        }
    }

    func didReceiveNewMessage(entity: MessageEntity) {
        ChatILog("MessageManager didReceiveNewMessage entity: \(entity.id), \(entity.createdAt)")
        let exists = data.contains(where: { $0.messageID == entity.id })
        if exists == true {
            return
        }
        // Update last read time
        chatOperator.unHide(id: chatId)
        if let newestMessage = data.first,
           entity.createdAt < newestMessage.date.currentTimestamp {
            // If the new message time is earlier than the latest time in the data source, the message list must be refreshed
            addMessages(entities: [entity])
        } else {
            // Simply insert at the end
            addMessage(entity: entity)
        }
    }
}

// MARK: - Private
extension MessageManager {

    /// Called after first entry
    private func initMessages(entities: [MessageEntity]) {
        guard data.isEmpty else {
            return
        }
        queue.async { [weak self] in
            guard let self else { return }
            // models are sorted oldest to newest
            let models = generateModels(entities: entities)
            var initMessageIndex: Int?
            if let initMessageId = config.initMessageId {
                // Scroll to the initMessageId position
                initMessageIndex = models.firstIndex(where: { model in
                    return model.messageID == initMessageId
                })
            }
            safeSetData(models: models)
            DispatchQueue.asyncMain { [weak self] in
                guard let self else { return }
                vc?.initData()
                if let initMessageIndex {
                    // When entering from message search, locate the target message while hidden to avoid list position flicker
                    vc?.scrollToCell(index: initMessageIndex, afterDelay: true)
                    vc?.showMessageView(afterDelay: true)
                } else {
                    // For regular entry, locate first and then show, to avoid a small number of messages jumping as a whole in the inverted list
                    vc?.scrollToBottom()
                    vc?.showMessageView()
                }
            }
        }
    }

    /// Pull down to load history messages
    private func loadMoreMessages(entities: [MessageEntity]) {
        guard !data.isEmpty else {
            return
        }
        queue.async { [weak self] in
            guard let self else { return }
            let hasMore = !fetcher.reachEnd
            guard entities.count > 0 else {
                DispatchQueue.asyncMain { [weak self] in
                    guard let self else { return }
                    vc?.loadMoreData(count: 0, hasMore: hasMore)
                }
                return
            }
            let oldCount = data.count
            // models are already sorted newest to oldest
            let models = generateAndAppendModels(entities: entities)
            let newCount = models.count
            let countOffset = newCount - oldCount
            safeSetData(models: models)
            DispatchQueue.asyncMain { [weak self] in
                guard let self else { return }
                vc?.loadMoreData(count: countOffset, hasMore: hasMore)
            }
        }
    }

    /// Pull up to load new data
    private func pullMoreMessages(entities: [MessageEntity]) {
        guard !data.isEmpty else {
            return
        }
        queue.async { [weak self] in
            guard let self else { return }
            let hasMore = !fetcher.reachTop
            guard entities.count > 0 else {
                DispatchQueue.asyncMain { [weak self] in
                    guard let self else { return }
                    vc?.pullRefreshData(count: 0, hasMore: hasMore)
                }
                return
            }
            let oldCount = data.count
            // models are already sorted newest to oldest
            let models = generateAndInsertModels(entities: entities)
            let newCount = models.count
            let countOffset = newCount - oldCount
            safeSetData(models: models)
            DispatchQueue.asyncMain { [weak self] in
                guard let self else { return }
                vc?.pullRefreshData(count: countOffset, hasMore: hasMore)
            }
        }
    }

    /// Adds a message at the bottom; since the list is inverted, the new entity is inserted at the top of the data source
    private func addMessage(entity: MessageEntity) {
        queue.async { [weak self] in
            guard let self else { return }
            // models are already sorted newest to oldest
            let models = generateAndInsertModels(entities: [entity])
            safeSetData(models: models)
            DispatchQueue.asyncMain { [weak self] in
                guard let self else { return }
                let isSelf = entity.pubkey == keyPair.publicKeyHex
                // Must be called before refreshData
                let shouldScrollToLastCell = vc?.shouldScrollToBottom() == true
                vc?.refreshData()
                vc?.showMessageView()
                if isSelf || shouldScrollToLastCell {
                    vc?.scrollToBottom()
                }
            }
        }
    }

    /// Adds message data and re-sorts the list data
    private func addMessages(entities: [MessageEntity]) {
        queue.async { [weak self] in
            guard let self else { return }
            // The callback entities may be unordered; use merge to reorder the data
            let models = generateAndMergeModels(entities: entities)
            // Assign the final result to orderedData
            safeSetData(models: models)
            DispatchQueue.asyncMain { [weak self] in
                guard let self else { return }
                vc?.refreshData()
                vc?.showMessageView()
                vc?.scrollToBottom()
            }
        }
    }

}
