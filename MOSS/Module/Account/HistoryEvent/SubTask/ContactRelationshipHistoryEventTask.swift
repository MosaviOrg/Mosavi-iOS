//
//  ContactRelationshipHistoryEventTask.swift
//  MOSS
//

import MossClientDB
import MossClientRelay
import Foundation
import MossNostrKit

extension SettingsEntityName {
    /// Marks whether the "my contact requests" task has finished; considered finished after 3 consecutive queries return no data
    static var taskEndedOfContactRelationship = registerName("taskEndedOfContactRelationship")
    /// Records the minimum time of the events returned last time; the next query goes backward in history from this time
    static var untilOfContactRelationship = registerName("untilOfContactRelationship")
}

/// Events I sent and events I received
class ContactRelationshipHistoryEventTask: GetHistoryEventTask, HistoryEventTaskProtocol {
    static var alreadyFetched: Bool = false

    required init(keyPair: KeyPair) {
        let pubkey = keyPair.publicKeyHex
        let filter = Filter(
            authors: [pubkey],
            kinds: [EventKind.contactRelationship.rawValue]
        )
        let filter2 = Filter(
            kinds: [EventKind.contactRelationship.rawValue],
            identifier: [pubkey]
        )
        // let until: Int? = SettingsOpr.shared.findByName(name: .untilOfContactRelationship)
        let subId = String(describing: Self.self)
        super.init(subId: subId, filters: [filter, filter2])
        completion = { [weak self] events in
            guard let self else {
                return
            }
            taskCompletion(events: events)
        }
    }

    func taskCompletion(events: [NostrEvent]) {
        if events.count > 0 {
            // Update until
            let nextUntil = until
            try? settingsOpr.upsertUntil(name: .untilOfContactRelationship, value: nextUntil)

            // Send events to contactApplySubscribeEvents, to be handled by RelayEventHandler
            for event in events {
                eventPublisher.send(event, from: .historyTask)
            }
        }

        // All data has been processed
        if isCompleted() {
            finish()
        }
    }

    func runTask() async -> HistoryEventTaskResult {
        await run()
        return .fetchSucceed(nil)
    }

    func finish() {
        // Mark as fully queried
        try? settingsOpr.upsert(name: .taskEndedOfContactRelationship, value: true)
    }
}
