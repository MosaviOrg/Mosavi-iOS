//
//  BotTask.swift
//  MOSS
//

import Foundation
import MossClientNet
import MossClientRelay
import MossNostrKit

/// Fetches and sets the bot pubkey on cold or warm start
class BotTask: HistoryEventTaskProtocol, AwakenTaskProtocol {
    static var alreadyFetched: Bool = false
    let name: AwakenTaskName = .BotTask
    let keyPair: KeyPair

    required init(keyPair: KeyPair) {
        self.keyPair = keyPair
    }

    func runTask() async -> HistoryEventTaskResult {
        do {
            try await initBotPubkey()
            return .fetchSucceed(nil)
        } catch {
            return .fetchFailed(error)
        }
    }

    func runTask() async -> Any? {
        try? await initBotPubkey()
        return nil
    }

    private func initBotPubkey() async throws {
        let apiService = MossApiService(keyPair: keyPair)
        let botPubkey = try await apiService.getBotPubkey()
        BotPubkeyCache.shared.setPubkey(botPubkey)
    }

    func finish() {
        // do nothing
    }
    func shouldSkip(from: TaskStartedFrom) -> Bool {
        return false
    }
}
