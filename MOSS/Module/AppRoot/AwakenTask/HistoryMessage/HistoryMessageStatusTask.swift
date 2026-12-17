//
//  HistoryMessageStatusTask.swift
//  MOSS
//

import MossClientDB
import MossNostrKit

/// Checks the status of the history message task
class HistoryMessageStatusTask: AwakenTaskProtocol {

    var name: AwakenTaskName = .HistoryMessageStatusTask

    var settingsOpr: SettingsOpr {
        SettingsOpr.shared
    }

    var publisher: AwakenTasksPublisher {
        AwakenTasksPublisher.shared
    }

    required init(keyPair: KeyPair) {}

    func runTask() async -> Any? {
        // Check task status
        let status = FetchHistoryMessageManager.taskStatus()
        switch status {
        case .completed:
            publisher.safeSetHistoryMessageTaskStatus(.completed)
        case .failed:
            publisher.safeSetHistoryMessageTaskStatus(.failed)
        case .pending:
            publisher.safeSetHistoryMessageTaskStatus(.pending)
        }
        return nil
    }
}
