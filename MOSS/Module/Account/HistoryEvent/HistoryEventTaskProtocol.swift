//
//  HistoryEventTaskProtocol.swift
//  MOSS
//

import MossClientDB
import MossClientRelay
import MossNostrKit

enum HistoryEventTaskResult {
    case fetchFailed(Error)
    case fetchSucceed(Any?)
}

enum TaskStartedFrom {
    case login
    case signup
}

/// Tasks must conform to this protocol
protocol HistoryEventTaskProtocol {

    /// Already Fetched history event
    static var alreadyFetched: Bool { get }

    /// Current user KeyPair
    init(keyPair: KeyPair)

    @discardableResult
    func runTask() async -> HistoryEventTaskResult

    /// Determines whether the task needs to run, based on where the task was started from
    /// - Parameter from: The source that started the task
    func shouldSkip(from: TaskStartedFrom) -> Bool

    /// Ends the task manually without fetching data, marking it as completed directly in the database; used when registering a user
    func finish()
}

extension HistoryEventTaskProtocol {
    var alreadyFetched: Bool {
        return Self.alreadyFetched
    }
    var eventPublisher: RelayEventPublisher {
        return RelayEventPublisher.shared
    }
    var settingsOpr: SettingsOpr {
        return SettingsOpr.shared
    }
    func shouldSkip(from: TaskStartedFrom) -> Bool {
        switch from {
        case .login:
            return false
        case .signup:
            return true
        }
    }
}
