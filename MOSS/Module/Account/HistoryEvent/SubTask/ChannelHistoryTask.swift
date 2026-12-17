//
//  ChannelHistoryTask.swift
//  MOSS
//

import MossClientRelay
import MossNostrKit

/// Channel history task
/// Pulls my channel list during login to initialize the local channel cache.
class ChannelHistoryTask: HistoryEventTaskProtocol {
    static var alreadyFetched: Bool {
        return false
    }

    let keyPair: KeyPair

    required init(keyPair: KeyPair) {
        self.keyPair = keyPair
    }

    func runTask() async -> HistoryEventTaskResult {
        do {
            try await ChatServiceInstance()?.runChannelHistoryTask(keyPair: keyPair)
            return .fetchSucceed(.nil)
        } catch {
            APPELog("ChannelHistoryTask runTask error: \(error)")
            return .fetchFailed(error)
        }
    }

    func finish() {

    }
}
