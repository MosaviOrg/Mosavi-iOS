//
//  GroupUpgradeTask.swift
//  MOSS
//

import MossClientRelay
import MossNostrKit

/// Upgrades an old group to a new group Added in 1.8.0
class GroupUpgradeTask: HistoryEventTaskProtocol {
    static var alreadyFetched: Bool {
        return false
    }

    let keyPair: KeyPair

    required init(keyPair: KeyPair) {
        self.keyPair = keyPair
    }

    func runTask() async -> HistoryEventTaskResult {
        do {
            try await ChatServiceInstance()?.runGroupUpgradeTask(keyPair: keyPair)
            return .fetchSucceed(.nil)
        } catch {
            APPELog("GroupUpgradeTask runTask error: \(error)")
            return .fetchFailed(error)
        }
    }

    func finish() {

    }
}
