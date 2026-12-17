//
//  GroupHistoryTask.swift
//  MOSS
//

import MossClientRelay
import MossNostrKit

/// Group history task Added in 1.8.0
class GroupHistoryTask: HistoryEventTaskProtocol {
    static var alreadyFetched: Bool {
        return false
    }

    let keyPair: KeyPair

    required init(keyPair: KeyPair) {
        self.keyPair = keyPair
    }
    
    func runTask() async -> HistoryEventTaskResult {
        do {
            try await ChatServiceInstance()?.runGroupHistoryTask(keyPair: keyPair)
            return .fetchSucceed(.nil)
        } catch {
            APPELog("GroupHistoryTask runTask error: \(error)")
            return .fetchFailed(error)
        }
    }
    
    func finish() {

    }
}
