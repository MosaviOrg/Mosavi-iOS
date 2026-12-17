//
//  ChatBurnAfterReadService.swift
//  MOSS
//

import MossClientNet

import MossClientDB
import MossKit
import MossNostrKit

enum ChatBARError: Error {
    case invalidChat
}

class ChatBurnAfterReadService {
    internal let queue = DispatchQueue(label: "com.moss.burnAfterReadService")
    private let debouncer = Debouncer(interval: 0.2)
    let keyPair: KeyPair
    let apiService: MossApiService

    private var tasks: [Task<Void, Never>] = []
    private var messagesToBurn: [String: Int64] = [:]
    /// Records group message gift wrap ID --> rumor message ID
    private var giftWrapRecord: [String: String] = [:]

    /// Stores the burnAt time of all messages, deduplicated and sorted ascending
    /// [ ( chatID: String, burnAt: Int64 ) ] one entry per chat
    internal var refreshTimes: [(chatID: String, burnAt: Int64)] = []
    /// Periodically checks refreshTimes, refreshes the chat list and updates lastMessage
    internal var refreshTimer: DispatchSourceTimer?

    var messageOpr: MessageOpr { MessageOpr.shared }
    var recordOpr: GiftWrapRecordOpr { GiftWrapRecordOpr.shared }
    var tasksOpr: TasksOpr { TasksOpr.shared }

    init(keyPair: KeyPair) {
        self.keyPair = keyPair
        self.apiService = MossApiService(keyPair: keyPair)
    }

    func cancel() {
        // Cancel the debouncer
        debouncer.cancel()
        // Cancel all tasks
        tasks.forEach { task in
            task.cancel()
        }
        tasks.removeAll()
        clearTimer()
    }

    /// DM message read; add it to the pending list
    func readMessage(id: String, burnAt: Int64) {
        queue.async { [weak self] in
            guard let self = self else { return }

            // Add the message to the collection
            self.messagesToBurn[id] = burnAt
            // Debounce the sending
            self.debouncer.debounce { [weak self] in
                self?.flushBurnAfterReadQueue()
            }
        }
    }

    /// Group message read; add it to the pending list
    /// - Note: Group messages may be Gift Wrap messages; the matching gift wrap ID is looked up by id internally
    func readGroupMessage(id: String, burnAt: Int64) {
        // find gift wrap id
        let giftWrapID = recordOpr.find(rumorId: id)?.giftWrapId
        queue.async { [weak self] in
            guard let self = self else { return }

            if let giftWrapID {
                self.messagesToBurn[giftWrapID] = burnAt
                // Record group message gift wrap ID --> message ID
                self.giftWrapRecord[giftWrapID] = id
            } else {
                self.messagesToBurn[id] = burnAt
            }
            // Debounce the sending
            self.debouncer.debounce { [weak self] in
                self?.flushBurnAfterReadQueue()
            }
        }
    }

    /// On a normal response, update the message's burnAt or delete the message
    func updateMessageBurnAt(id: String, burnAt: Int64?, state: BurnAfterReadState) {
        // Shares the queue with writes to the group message mapping; takes and removes the matching rumor message ID.
        let messageID = queue.sync {
            giftWrapRecord.removeValue(forKey: id) ?? id
        }
        switch state {
        case .read:
            try? messageOpr.updateBurnAt(id: messageID, burnAt: burnAt ?? 0)
        case .expired:
            // Expired; delete the message
            messageOpr.delete(id: messageID)
        case .unread:
            break
        }
    }

    // MARK: - Private Methods

    private func flushBurnAfterReadQueue() {
        queue.async { [weak self] in
            guard let self = self else { return }

            let messagesToSend = self.messagesToBurn
            self.messagesToBurn = [:]

            sendBurnAfterReadRequest(params: messagesToSend)
        }
    }

    /// Sends the read request
    private func sendBurnAfterReadRequest(params: [String: Int64]) {
        guard !params.isEmpty else { return }

        let task = Task { [weak self] in
            guard let self else { return }
            let _params = params.map { BurnAfterReadParameters(id: $0.key, burnAt: $0.value) }
            do {
                let responseData = try await apiService.readBARMessages(params: _params)
                for item in responseData {
                    updateMessageBurnAt(id: item.id, burnAt: item.burnAt, state: item.state)
                }
            } catch {
                ChatELog("ChatBurnAfterReadService Failed to send burn after read, error: \(error)")
                recordFailedRequest(params: _params)
                // If the request fails, update the message state with the current data
                for item in _params {
                    updateMessageBurnAt(id: item.id, burnAt: item.burnAt, state: .read)
                }
            }
        }
        // record all tasks
        tasks.append(task)
    }

    /// Records failed requests, usable for retry or logging
    private func recordFailedRequest(params: [BurnAfterReadParameters]) {
        guard let paramsString = params.toJsonString() else {
            return
        }
        try? tasksOpr.insert(type: .syncBAR, params: paramsString)
    }

}
