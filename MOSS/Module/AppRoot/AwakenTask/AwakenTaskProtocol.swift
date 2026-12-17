//
//  AwakenTaskProtocol.swift
//  MOSS
//

import MossNostrKit

enum AwakenTaskName: String {
    case ReSubscribeTask
    case NewestEventTask
    case CallRecoveryAwakenTask
    case FetchMessageTask
    case BotTask
    case ExtensionGroupKeyTask
    case TeamMessageTask
    case HistoryMessageStatusTask
    case BurnAfterReadTask
    case GroupTask
    case ChannelTask
    case ChannelMessageSyncTask
    case GroupUpgradeAwakenTask
}

protocol AwakenTaskProtocol {

    var name: AwakenTaskName { get }

    init(keyPair: KeyPair)

    @discardableResult
    func runTask() async -> Any?

    func shouldSkip() -> Bool
}

extension AwakenTaskProtocol {
    func shouldSkip() -> Bool {
        // Not skipped by default
        return false
    }
}
