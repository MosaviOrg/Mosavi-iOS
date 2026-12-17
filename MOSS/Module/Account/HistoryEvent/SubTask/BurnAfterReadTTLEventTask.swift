//
//  BurnAfterReadTTLEventTask.swift
//  MOSS
//

import MossClientDB
import MossClientRelay
import MossNostrKit

/// Fetches the user's burn-after-reading TTL setting events
class BurnAfterReadTTLEventTask: HistoryEventTaskProtocol {
    static var alreadyFetched: Bool = false

    let pubkey: String
    required init(keyPair: KeyPair) {
        self.pubkey = keyPair.publicKeyHex
    }

    func runTask() async -> HistoryEventTaskResult {
        await fetchChatTTLEvent()
        return .fetchSucceed(nil)
    }

    private func fetchChatTTLEvent() async {
        // Setting events I sent
        let filter1 = Filter(
            authors: [pubkey],
            kinds: [EventKind.burnAfterReadTTL.rawValue]
        )
        // Setting events sent to me
        let filter2 = Filter(
            kinds: [EventKind.burnAfterReadTTL.rawValue],
            pubkeys: [pubkey]
        )
        // Fetch the TTL settings of all groups
        let groupGenkeys = GroupKeyOpr.shared.findAllNewestGenkeys()
        let genPubkeys = groupGenkeys.map { $0.pubkey }
        let filter3 = Filter(
            kinds: [EventKind.burnAfterReadTTL.rawValue],
            pubkeys: genPubkeys
        )
        let filters = [filter1, filter2, filter3]
        let task = GetHistoryEventTask(
            subId: "chat_burn_after_read_ttl",
            filters: filters
        )

        task.completion = { [weak self] events in
            guard let self else { return }
            eventPublisher.send(events, from: .historyTask)
        }
        await task.run()
    }

    func finish() {}
}
