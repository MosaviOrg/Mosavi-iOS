//
//  ChatMessageStore.swift
//  MOSS
//

import MossClientDB
import Foundation

struct ChatMsgFetcherConfiguration {
    let chatId: String
    let chatType: ChatType

    var initMessageId: String?
    var initMessageCreatedAt: Int64?
}

class ChatMsgFetcher {
    /// Message pagination direction.
    internal enum MessagePaginationDirection {
        case older
        case newer
    }

    weak var delegate: ChatMsgFetcherDelegate?

    private let lock = NSLock()

    /// Loads forward from since
    /// Defaults to config.initMessageCreatedAt; may be nil
    internal var _since: Int64?

    /// Whether newer messages are loading
    var pulling: Bool = false
    /// Whether the latest message has been reached (Top means the bottom of the message page)
    var reachTop: Bool = false

    /// Loads backward from until
    /// Defaults to the current time, so the latest messages load on first entry
    /// _until is modified if config.initMessageCreatedAt exists
    internal var _until: Int64?

    /// Whether history messages are loading
    var loading: Bool = false
    /// Whether there are no more history messages (End means the top of the message page)
    var reachEnd: Bool = false
    /// Timestamp of the deleted messages
    internal var deletedMsgAt: Int64 = 0
    /// Task that prepares the next page of messages
    internal var prepareNextPageTask: Task<Void, Never>?

    internal var messageOpr: MessageOpr {
        MessageOpr.shared
    }

    internal var chatOpr: ChatOpr {
        ChatOpr.shared
    }

    static let InitMessageCount: Int = 40
    /// Number of messages loaded per page
    static let LoadMoreMessageLimit: Int = 20

    // MARK: - Init

    var chatId: String {
        return config.chatId
    }
    var chatType: ChatType {
        return config.chatType
    }

    let config: ChatMsgFetcherConfiguration
    let initChat: ChatEntity?

    init(config: ChatMsgFetcherConfiguration) {
        self.config = config
        self.initChat = ChatOpr.shared.find(id: config.chatId)
        if let deletedMsgAt = self.initChat?.deletedMsgAt {
            self.deletedMsgAt = deletedMsgAt
        }
        if let initMessageCreatedAt = config.initMessageCreatedAt {
            self._until = initMessageCreatedAt
            self._since = initMessageCreatedAt
        }
        addObserver()
    }

    deinit {
        ChatILog("ChatMsgFetcher deinit for chatId: \(self.chatId)")
        // prepareNextPageTask?.cancel()
        NotificationCenter.default.removeObserver(self)
    }

    func cancelAllTasks() {
        prepareNextPageTask?.cancel()
    }

    // MARK: - private

    /// Adds observers to receive new messages
    private func addObserver() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(receiveNewMessages(notification:)),
            name: .NewMessageDidReceived,
            object: nil
        )
    }

    @objc private func receiveNewMessages(notification: Notification) {
        // Only accept new messages from notifications when the database has no newer data
        // Otherwise a new message could be inserted between two groups of history messages
        guard reachTop else {
            return
        }
        if let msg = notification.object as? MessageEntity, msg.chatId == chatId {
            ChatILog("chatMsgFetcher receiveNewMessages chatId: \(self.chatId), msgId: \(msg.id) singal msg")
            self.delegate?.didReceiveNewMessages(entities: [msg])
        } else if let msgs = notification.object as? [MessageEntity] {
            let newMsgs = msgs.filter { $0.chatId == self.chatId }
            ChatILog("chatMsgFetcher receiveNewMessages chatId: \(self.chatId), multi msgs count: \(msgs.count), newMsgs count: \(newMsgs.count)")
            self.delegate?.didReceiveNewMessages(entities: newMsgs)
        }
    }

    // MARK: - internal

    internal func checkLoading() -> Bool {
        lock.lock()
        defer {
            lock.unlock()
        }
        if loading {
            return true
        } else {
            loading = true
            return false
        }
    }

    internal func checkPulling() -> Bool {
        lock.lock()
        defer {
            lock.unlock()
        }
        if pulling {
            return true
        } else {
            pulling = true
            return false
        }
    }

    /// Sorted by createdAt descending
    internal func findMsgFromDb(until: Int64?, limit: Int = 20) -> (msgs: [MessageEntity], isReachEnd: Bool) {
        // [9,8,7,start,3,2,1]
        // A nil until avoids missing messages newer than the local time
        let dbMsgs = messageOpr.listWith(chatId: chatId, limit: limit, until: until, deletedMsgAt: deletedMsgAt)
        let isReachEnd = chatOpr.isReachEnd(id: chatId)

        return (dbMsgs, isReachEnd)
    }

    /// Fills in the messages of that second when the whole page falls within the same second; the result stays sorted oldest to newest.
    /// - Returns: the completed messages and the timestamp for the next database query.
    internal func completeMessagesWithSameCreatedAt(
        _ msgs: [MessageEntity],
        limit: Int,
        direction: MessagePaginationDirection
    ) -> (msgs: [MessageEntity], nextCreatedAt: Int64?) {
        // Empty data has no page boundary, so no completion or cursor update is needed.
        guard let firstMsg = msgs.first, let lastMsg = msgs.last else {
            return (msgs, nil)
        }

        // History messages use the oldest time and new messages use the newest time as the page boundary.
        let boundaryCreatedAt: Int64
        switch direction {
        case .older:
            boundaryCreatedAt = firstMsg.createdAt
        case .newer:
            boundaryCreatedAt = lastMsg.createdAt
        }

        // Only complete when the whole page is within the same second; otherwise keep the boundary second for the next page query.
        guard msgs.count >= limit, firstMsg.createdAt == lastMsg.createdAt else {
            return (msgs, boundaryCreatedAt)
        }

        // Query all valid messages within the boundary second so the rest of that second is not missed.
        let sameCreatedAtMsgs = messageOpr.listWithSameCreatedAt(
            chatId: chatId,
            createdAt: boundaryCreatedAt,
            deletedMsgAt: deletedMsgAt
        )
        // Do not advance the cursor when the query fails or there are no same-second messages, so the next page can re-query the boundary second.
        guard !sameCreatedAtMsgs.isEmpty else {
            return (msgs, boundaryCreatedAt)
        }

        // History pagination does not prepend special messages such as greeting and start-chat messages.
        let msgsToMerge: [MessageEntity]
        switch direction {
        case .older:
            msgsToMerge = sameCreatedAtMsgs.filter { !isSpecialHistoryMessage($0) }
        case .newer:
            msgsToMerge = sameCreatedAtMsgs
        }

        // Merge the original page with same-second messages, deduplicate by message ID, and restore oldest-to-newest order.
        let mergedMsgs = mergeMessagesById(msgs + msgsToMerge)
        // All same-second messages are loaded; advance the cursor past the boundary second to avoid repeated queries on the next page.
        let nextCreatedAt: Int64
        switch direction {
        case .older:
            nextCreatedAt = boundaryCreatedAt - 1
        case .newer:
            nextCreatedAt = boundaryCreatedAt + 1
        }
        return (mergedMsgs, nextCreatedAt)
    }

    /// Prepares the next page: checks the server status of unread burn-after-reading messages, filters out expired ones, and deletes the expired messages stored locally
    /// Prevents expired messages from loading and then instantly disappearing while the user browses history
    internal func prepareNextPageMsgs(until: Int64?, limit: Int = 20) {
        // Cancel the previous task
        prepareNextPageTask?.cancel()
        // Prepare the next page of data
        prepareNextPageTask = Task {
            do {
                _ = try await findMsgFromDbExcludeExpiredBARMessages(until: until, limit: limit)
            } catch {
                ChatELog("prepareNextPageMsgs exclude Expired BAR Messages canceled or error: \(error)")
            }
        }
    }

    // MARK: - special message

    /// - Parameters:
    ///   - msgs: messages sorted descending [9,8,7]
    /// - Returns: [9,8,7, special-6, special-5]
    internal func appendSpecialMsgs(until _until: Int64, msgs: [MessageEntity]) -> [MessageEntity] {
        // Query some special messages from the database, sorted descending
        let spacialMsgs = messageOpr.listSpecialWith(
            chatId: chatId,
            until: _until,
            deletedMsgAt: deletedMsgAt
        )
        if spacialMsgs.count > 0 {
            // Merge special messages with regular messages
            // Before merging, filter out special messages already present in msgs
            let msgs = msgs.filter { m in
                // Filter out messages that already exist
                return !spacialMsgs.contains(where: { m.id == $0.id })
            }
            // spacialMsgs are older than msgs, so append them after msgs
            let mergedMsgs = msgs + spacialMsgs
            return mergedMsgs
        }
        return msgs
    }

    /// Splits out the messages whose flag is start from the message list
    /// [1, 2, 3, 4, start, 6, 7, start, 8, 9] -> [1, 2, 3, 4, start]
    internal func splitWithFlagS(_ msgs: [MessageEntity]) -> [MessageEntity] {
        var arr: [MessageEntity] = []
        for m in msgs {
            arr.append(m)
            if m.extra?.fetchFlag == .start {
                break
            }
        }
        return arr
    }

    /// Deduplicates by message ID and sorts by creation time then insertion time, oldest to newest.
    private func mergeMessagesById(_ msgs: [MessageEntity]) -> [MessageEntity] {
        var uniqueMsgs: [String: MessageEntity] = [:]
        msgs.forEach { uniqueMsgs[$0.id] = $0 }
        return uniqueMsgs.values.sorted { lhs, rhs in
            if lhs.createdAt != rhs.createdAt {
                return lhs.createdAt < rhs.createdAt
            }
            let lhsInsertedAt = lhs.insertedAt ?? 0
            let rhsInsertedAt = rhs.insertedAt ?? 0
            if lhsInsertedAt != rhsInsertedAt {
                return lhsInsertedAt < rhsInsertedAt
            }
            return lhs.id < rhs.id
        }
    }

    /// Checks whether a message is a special message loaded separately at the end of the history list.
    private func isSpecialHistoryMessage(_ msg: MessageEntity) -> Bool {
        return msg.type == .greeting ||
            msg.type == .greetingHint ||
            msg.type == .startChat ||
            msg.type == .startChatHint
    }
}
