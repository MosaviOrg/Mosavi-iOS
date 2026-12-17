//
//  AwakenTasksManager.swift
//  MOSS
//

import Combine
import Foundation
import MossClientCore
import MossKit
import MossNostrKit

/// Manager for the tasks that fetch the newest events
/// Fetches the newest events every time a relay becomes available again.
class AwakenTasksManager {
    var publisher = AwakenTasksPublisher.shared
    var relayStateListener: AnyCancellable?

    private let keyPair: KeyPair

    /// Some filters in tasks use the current time as until;
    /// a single global now is used here to keep until consistent
    static var now: Int = Date().currentTimestamp
    let queue = DispatchQueue(label: "com.moss.awakenTaskManager", qos: .default)

    /// Task list and execution order
    private let tasksClass: [AwakenTaskProtocol.Type] = [
        BotTask.self,
        ReSubscribeTask.self,
        HistoryMessageStatusTask.self,
        GroupAwakenTask.self,
        ChannelAwakenTask.self,
        NewestEventTask.self,
        CallRecoveryAwakenTask.self,
        FetchMessageTask.self,
        ChannelMessageSyncAwakenTask.self,
        TeamMessageTask.self,
        BurnAfterReadTask.self,
        GroupUpgradeAwakenTask.self
    ]

    private var tasks: [AwakenTaskProtocol] = []
    private var task: Task<(), Never>?
    /// Task generation; only the latest generation may update the final state.
    private var taskNumber: Int = 0
    /// Runs once each time the app enters the background
    var extensionGroupKeyTask: ExtensionGroupKeyTask?

    // MARK: - init Public
    init(keyPair: KeyPair) {
        AwakenTasksPublisher.resetStatus()
        self.keyPair = keyPair
        appStatusListener.addDelegate(self)
        buildTasks()
        observeRelayState()
        extensionGroupKeyTask = ExtensionGroupKeyTask(keyPair: keyPair)
    }

    deinit {
        appStatusListener.removeDelegate(self)
        relayStateListener?.cancel()
    }

    /// Start tasks
    func startTasks() {
        self.safeSetNewsetEventFetchStatus(.running)
        queue.async { [self] in
            self.taskNumber += 1
            let taskID = self.taskNumber
            let taskName = "Task_\(taskID)"
            self.task = Task { [weak self] in
                let startTime = Date()
                MSLogger.info("AwakenTasksManager startTasks \(taskName)")
                do {
                    try await self?.execTasks(name: taskName)
                    self?.finishTask(taskID: taskID, taskName: taskName, startTime: startTime, error: nil)
                } catch {
                    self?.finishTask(taskID: taskID, taskName: taskName, startTime: startTime, error: error)
                }
            }
        }
    }

    func cancelAllTasks() {
        queue.async {
            self.taskNumber += 1
            MSLogger.info("AwakenTasksManager cancelAllTasks number: \(self.taskNumber)")
            self.task?.cancel()
            self.task = nil
        }
    }

    func safeSetNewsetEventFetchStatus(_ state: AwakenTasksPublisher.Status) {
        queue.async {
            self.publisher.newsetEventFetchStatus = state
        }
    }

    // MARK: - Private

    private func buildTasks() {
        if tasks.count > 0 {
            return
        }
        tasksClass.forEach { taskClass in
            let task = taskClass.init(keyPair: keyPair)
            tasks.append(task)
        }
    }

    private func finishTask(taskID: Int, taskName: String, startTime: Date, error: Error?) {
        queue.async {
            guard self.taskNumber == taskID else {
                return
            }

            let endTime = Date()
            let duration = endTime.timeIntervalSince(startTime)
            // Mark as completed; otherwise it would keep showing running
            self.publisher.newsetEventFetchStatus = .finish
            self.task = nil

            if let error {
                MSLogger.error("AwakenTasksManager execTasks \(taskName) error: \(error), duration: \(duration) s")
            } else {
                MSLogger.info("AwakenTasksManager execTasks \(taskName) finished duration: \(duration) s")
            }
        }
    }

    private func execTasks(name: String) async throws {
        MSLogger.info("AwakenTasksManager execTasks \(name)")
        // Update now
        AwakenTasksManager.now = Date().currentTimestamp
        for task in tasks {
            if task.shouldSkip() {
                continue
            }

            try Task.checkCancellation()
            await task.runTask()
            MSLogger.info("AwakenTasksManager execTasks \(name) task: \(task.name.rawValue) finish")
        }
        try Task.checkCancellation()
        MSLogger.info("AwakenTasksManager execTasks \(name) all tasks finish")
    }
}
