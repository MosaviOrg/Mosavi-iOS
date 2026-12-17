//
//  NewestEventTask.swift
//  MOSS
//

import MossClientDB
import MossClientCore
import MossClientRelay
import Foundation
import MossNostrKit

/// Task that fetches the newest events
class NewestEventTask: AwakenTaskProtocol {
    let EOSE_TIMEOUT = 10.0

    private let pubkey: String
    private let keyPair: KeyPair

    private var sinceOfCommonSubReceive: Int?
    private var sinceOfCommonSubSend: Int?
    // until is the current time
    private var until: Int {
        return AwakenTasksManager.now
    }

    private var settingsOpr: SettingsOpr {
        return SettingsOpr.shared
    }
    private var groupKeyOpr: GroupKeyOpr {
        return GroupKeyOpr.shared
    }

    required init(keyPair: KeyPair) {
        self.keyPair = keyPair
        self.pubkey = keyPair.publicKeyHex
    }

    let name: AwakenTaskName = .NewestEventTask

    func runTask() async -> Any? {
        initSubTime()  // Initialize subscription time
        try? await execFetch()
        // Wait for relayEventHandler to process all events
        // Otherwise, when fetching chat messages, groups obtained by the task may not be inserted into the chat table in time
        // causing FetchMessageTask to fail to find the chat
        // and group chats would have no messages after entering the chat list
        waitingForRelayEventHandler()
        return nil
    }

    private func execFetch() async throws {
        let filters = generateFilters(pubkey: pubkey)
        if filters.count == 0 {
            return
        }
        let subId = String(describing: Self.self)
        let fetcher = EventsFetcher(subId: subId, eoseTimeout: self.EOSE_TIMEOUT)
        let events = try await fetcher.fetchAsync(filters: filters)
        try Task.checkCancellation()
        MSLogger.info("NewestEventTask execFetch events count: \(events.count)", category: .event)

        for e in events.reversed() {
            RelayEventPublisher.shared.send(e, from: .newestTask)
        }
        try Task.checkCancellation()
    }

    private func initSubTime() {
        sinceOfCommonSubSend = settingsOpr.findByName(name: .sinceOfCommonSubSend)
        sinceOfCommonSubReceive = settingsOpr.findByName(name: .sinceOfCommonSubReceive)
    }

    /// - Returns: The returned filters do not include kind 4 events
    private func generateFilters(pubkey: String) -> [Filter] {
        var filters: [Filter] = []

        // since is the timestamp of the newest event fetched last time
        if let sinceOfCommonSubSend {
            // Fetch new events I sent
            let filters1 = CommonSubscriber.generateSubSendFilters(
                myPubkey: pubkey,
                since: sinceOfCommonSubSend,
                until: until
            )
            filters.append(contentsOf: filters1)
        }
        if let sinceOfCommonSubReceive {
            // Fetch new events sent to me
            let filters2 = CommonSubscriber.generateSubReceiveFilters(
                myPubkey: pubkey,
                // Add possibly missed events
                since: sinceOfCommonSubReceive - 24 * 3600,
                until: until
            )
            filters.append(contentsOf: filters2)

            /* Fetch group message recall events */
            let genPubkeys = groupKeyOpr.findGenPubkeys()
            if genPubkeys.count > 0 {
                let filter4 = Filter(
                    kinds: [
                        // Group message recall event
                        EventKind.deletion.rawValue
                    ],
                    pubkeys: genPubkeys,
                    since: sinceOfCommonSubReceive + 1,
                    until: until
                )
                filters.append(filter4)
            }

            /* Fetch channel message deletion events */
            let channelIds = ChannelMetadataOpr.shared.listJoiningChannels()
                .filter { $0.disbanded == false }
                .map { $0.id }
            if channelIds.count > 0 {
                let filter5 = Filter(
                    kinds: [
                        // Channel blocklist message deletion event
                        EventKind.deletion.rawValue
                    ],
                    pubkeys: channelIds,
                    since: sinceOfCommonSubReceive + 1,
                    until: until
                )
                filters.append(filter5)
            }
        }

        if filters.count > 10 {
            MSLogger.error("Too many filters: \(filters.count)")
        }

        return filters
    }

    private func waitingForRelayEventHandler() {
        relayEventHandlerGroup.wait()
    }
}
