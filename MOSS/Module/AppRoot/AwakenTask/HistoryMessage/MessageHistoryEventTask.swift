//
//  MessageHistoryEventTask.swift
//  MOSS
//

import MossClientDB
import MossClientCore
import MossClientRelay
import Foundation
import MossNostrKit

extension SettingsEntityName {
    /// Marks whether the "fetch 20 chat records" task has finished; considered finished once all users have been queried once
    static var taskEndedOfDirectMessage = registerName("taskEndedOfDirectMessage")
}

class MessageHistoryEventTask {
    let LIMIT = 30
    let EOSE_TIMEOUT = 60.0

    /// Contact list that has not finished fetching data
    private var list: [ChatEntity] = []
    private var keyPair: KeyPair
    private let pubkey: String
    private var settingsOpr: SettingsOpr {
        SettingsOpr.shared
    }

    init(keyPair: KeyPair) {
        self.keyPair = keyPair
        self.pubkey = keyPair.publicKeyHex
    }

    func runTask() async throws {
        list = getChats()
        // History messages are fetched after login and share the sinceOfDenseFetchMessage since value with AwakenTask message fetching
        // which would leave history messages incomplete, so sinceOfDenseFetchMessage is no longer used here
        // let sinceOfDenseFetchMessage: Int? = settingsOpr.findByName(name: .sinceOfDenseFetchMessage)
        // let since = sinceOfDenseFetchMessage ?? 0
        let since = 0
        let until = Date().currentTimestamp

        let fetcher = DenseFetchMessage(keyPair: keyPair, list: list, since: since + 1, until: until, limit: LIMIT, eoseTimeout: EOSE_TIMEOUT)
        fetcher.scene = .historyTask
        do {
            var maxCreatedAt: Int64?
            try await fetcher.execFetch { [weak self] data in
                // handle data
                guard let self else { return }

                for (chatId, messages) in data {
                    self.handleData(chatId: chatId, messages: messages)
                    // Record that the current chatId has been queried
                    try? MessageHistoryRecordOpr.shared.upsert(name: chatId)
                    // Use the newest message time as since
                    if let maxMsg = messages.first, maxMsg.createdAt > (maxCreatedAt ?? 0) {
                        maxCreatedAt = maxMsg.createdAt
                    }
                }
            }
            // After all data is processed, update the newest message time
            if let max = maxCreatedAt {
                try? self.settingsOpr.upsertSince(name: .sinceOfDenseFetchMessage, value: Int(max))
            }

            finish()
        } catch {
            MSLogger.error("DirectMessageHistoryEventTask DenseFetchMessage error: \(error)")
            try? settingsOpr.upsert(name: .taskEndedOfDirectMessage, value: false)
            throw error
        }
    }

    private func finish() {
        // After finishing, mark as fully queried
        try? settingsOpr.upsert(name: .taskEndedOfDirectMessage, value: true)
    }

    // Get the Chat list
    private func getChats() -> [ChatEntity] {
        // The history message task only pulls DM and group chat messages.
        let chats = ChatOpr.shared.listAll().filter { chat in
            switch chat.type {
            case .dm, .group:
                return true
            case .channel, .team:
                return false
            }
        }
        let records = MessageHistoryRecordOpr.shared.list()

        let tempList: [ChatEntity] = chats.filter { chat in !records.contains { $0.name == chat.id } }

        return tempList
    }

    private func getChat(chatId: String) -> ChatEntity? {
        let chat = list.first { $0.id == chatId }
        return chat
    }

    private func handleData(chatId: String, messages msgs: [MessageEvent]) {
        guard let chat = getChat(chatId: chatId) else {
            return
        }
        // Keep only messages after the chat was deleted
        let messages = msgs.filter { $0.createdAt > chat.deletedMsgAt }
        if messages.count == 0 {
            return
        }

        let marker = MarkDenseFetchFlag()
        let markResult = marker.markFetchFlag(messages: messages)
        var newMessages: [MessageEventHandler.ProcessMessage] = []
        let messageEventHandler = MessageEventHandler(keyPair: keyPair)
        for (event, extra) in markResult {
            if let result = try? messageEventHandler.processMessageEvent(event: event, extra: extra, from: .historyTask) {
                newMessages.append(result)
            }
        }
        if newMessages.count > 0 {
            // Insert into the database
            let messageOpr = MessageOpr.shared
            _ = messageOpr.insertMany(data: newMessages.map { ($0.event, $0.plaintext, $0.extra) }, isNotify: true)
        }
    }
}
