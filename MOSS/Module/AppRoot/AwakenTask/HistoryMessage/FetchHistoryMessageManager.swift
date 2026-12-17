//
//  FetchHistoryMessageManager.swift
//  MOSS
//

import MossClientDB
import Foundation
import MossNostrKit

class FetchHistoryMessageManager {
    enum TaskStatus: Int {
        case failed = 0
        case pending = 1
        case completed = 2
    }

    let task: MessageHistoryEventTask
    private var _task: Task<(), Never>?

    var settingsOpr: SettingsOpr {
        SettingsOpr.shared
    }

    var publisher: AwakenTasksPublisher {
        AwakenTasksPublisher.shared
    }

    init(keyPair: KeyPair) {
        task = MessageHistoryEventTask(keyPair: keyPair)
    }

    func runTask() {
        // Check whether the task has finished
        let status = FetchHistoryMessageManager.taskStatus()
        switch status {
        case .completed:
            // Task finished
            publisher.safeSetHistoryMessageTaskStatus(.completed)
        case .failed:
            // Task failed; execution is triggered manually by the user
            publisher.safeSetHistoryMessageTaskStatus(.failed)
        case .pending:
            // Task not started; run it
            publisher.safeSetHistoryMessageTaskStatus(.pending)
            _task = Task {
                // Run the task on the main thread
                await self.exec()
            }
        }
    }

    func cancelTask() {
        // Cancel the task
        _task?.cancel()
    }

    func exec() async {
        do {
            try await task.runTask()
            // Task finished successfully
            publisher.safeSetHistoryMessageTaskStatus(.completed)
        } catch {
            // Task failed
            publisher.safeSetHistoryMessageTaskStatus(.failed)
        }
    }

    /// Get task status
    static func taskStatus() -> TaskStatus {
        // After the task finishes, update settings
        let data: Bool? = SettingsOpr.shared.findByName(name: .taskEndedOfDirectMessage)
        if data == nil {
            // No record means the task has not started
            return .pending
        }
        if data == false {
            // A record of false means the task failed
            return .failed
        }
        // A record of true means the task finished successfully
        return .completed
    }

    static func resetTaskStatus() {
        // Reset task status
        try? SettingsOpr.shared.delete(name: .taskEndedOfDirectMessage)
        AwakenTasksPublisher.shared.safeSetHistoryMessageTaskStatus(.pending)
    }

    static func taskCompleted() {
        // Task finished
        try? SettingsOpr.shared.upsert(name: .taskEndedOfDirectMessage, value: true)
        AwakenTasksPublisher.shared.safeSetHistoryMessageTaskStatus(.completed)
    }

    static func taskFailed() {
        // Task failed
        try? SettingsOpr.shared.upsert(name: .taskEndedOfDirectMessage, value: false)
        AwakenTasksPublisher.shared.safeSetHistoryMessageTaskStatus(.failed)
    }
}
