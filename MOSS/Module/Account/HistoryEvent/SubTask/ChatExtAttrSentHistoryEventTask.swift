//
//  ChatExtAttrSentHistoryEventTask.swift
//  MOSS
//

import MossClientDB
import MossClientRelay
import Foundation
import MossNostrKit

extension SettingsEntityName {
    /// Marks whether the "contact extended attributes" task has finished; considered finished after 3 consecutive queries return no data
    static var taskEndedOfChatExtAttrSent = registerName("taskEndedOfChatExtAttrSent")
    /// The until time used when querying history data for "contact extended attributes"
    static var untilOfChatExtAttrSent = registerName("untilOfChatExtAttrSent")
}

class ChatExtAttrSentHistoryEventTask: GetHistoryEventTask, HistoryEventTaskProtocol {
    static var alreadyFetched: Bool = false

    required init(keyPair: KeyPair) {
        let pubkey = keyPair.publicKeyHex
        // let until: Int? = SettingsOpr.shared.findByName(name: .untilOfChatExtAttrSent)
        // Events I sent
        let filter = Filter(
            authors: [pubkey],
            kinds: [EventKind.chatExtAttr.rawValue]
        )
        let subId = String(describing: Self.self)
        super.init(subId: subId, filters: [filter])
        completion = { [weak self] events in
            guard let self else {
                return
            }
            taskCompletion(events: events)
        }
    }

    func runTask() async -> HistoryEventTaskResult {
        await run()
        return .fetchSucceed(nil)
    }

    func taskCompletion(events: [NostrEvent]) {
        if events.count > 0 {
            // Update until
            let nextUntil = until
            try? settingsOpr.upsertUntil(name: .untilOfChatExtAttrSent, value: nextUntil)

            // Send events to chatExtAttrSubscribeEvents, to be handled by RelayEventHandler
            for event in events {
                eventPublisher.send(event, from: .historyTask)
            }
        }

        // All data has been processed
        if isCompleted() {
            finish()
        }
    }

    func finish() {
        // Mark as fully queried
        try? settingsOpr.upsert(name: .taskEndedOfChatExtAttrSent, value: true)
    }
}
