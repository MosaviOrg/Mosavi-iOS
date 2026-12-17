//
//  InitializeSince.swift
//  MOSS
//

import Foundation
import MossClientDB
import MossClientRelay
import MossKit
import MossNostrKit

/// Checks whether since exists and inserts the current time if not
/// Without a since, NewestEventTask.generateFilters cannot get a since and thus fetches no data,
/// which would make missed messages unrecoverable
class InitializeSinceTask: HistoryEventTaskProtocol {
    static var alreadyFetched: Bool = false
    required init(keyPair: KeyPair) {
        // do nothing
    }
    func runTask() async -> HistoryEventTaskResult {
        checkSince()
        return .fetchSucceed(nil)
    }

    /// Checks whether since exists on both login and sign-up, and inserts the current time if not
    /// Always returns false; never skipped
    func shouldSkip(from: TaskStartedFrom) -> Bool {
        return false
    }

    /// Checks whether since exists and inserts the current time if not
    /// Without a since, NewestEventTask.generateFilters cannot get a since and thus fetches no data
    private func checkSince() {
        let now = Date().currentTimestamp
        let sinceOfCommonSubSend: Int? = settingsOpr.findByName(name: .sinceOfCommonSubSend)
        if sinceOfCommonSubSend == nil {
            try? settingsOpr.upsertSince(name: .sinceOfCommonSubSend, value: now)
        }

        let sinceOfCommonSubReceive: Int? = settingsOpr.findByName(name: .sinceOfCommonSubReceive)
        if sinceOfCommonSubReceive == nil {
            try? settingsOpr.upsertSince(name: .sinceOfCommonSubReceive, value: now)
        }

        // sinceOfDenseFetchMessage is initialized by FetchMessageTask. The current time must not be used as since here, otherwise history messages cannot be fetched
    }

    func finish() {
        // do nothing
    }
}
