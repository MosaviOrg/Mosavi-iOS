//
//  HistoryEventTaskManager.swift
//  MOSS
//

import Foundation
import MossClientRelay
import MossNostrKit

/// Add tasks by extending the `HistoryEventTaskType` enum
enum HistoryEventTaskType: CaseIterable {
    case groupUpgrade  // Add in 1.8.0
    case userMetadata
    case contactRelationship
    case chatExtAttrSent
    case repairDMChat
    case initializeSince
    case addChatOfMe
    case group  // Add in 1.8.0 new group API task
    case channel
    case bot
    case burnAfterReadTTL

    var task: HistoryEventTaskProtocol.Type {
        switch self {
        case .groupUpgrade:
            return GroupUpgradeTask.self
        case .contactRelationship:
            return ContactRelationshipHistoryEventTask.self
        case .chatExtAttrSent:
            return ChatExtAttrSentHistoryEventTask.self
        case .repairDMChat:
            return RepairDMChatHistoryTask.self
        case .userMetadata:
            return UserMetadataTask.self
        case .initializeSince:
            return InitializeSinceTask.self
        case .addChatOfMe:
            return AddChatOfMeTask.self
        case .group:
            return GroupHistoryTask.self
        case .channel:
            return ChannelHistoryTask.self
        case .bot:
            return BotTask.self
        case .burnAfterReadTTL:
            return BurnAfterReadTTLEventTask.self
        }
    }
}

enum HistoryEventTaskError: Error {
    case alreadyRunning
}

protocol HistoryEventTaskManagerDelegate: AnyObject {
    func taskDidFinish(type: HistoryEventTaskType, result: HistoryEventTaskResult) throws
}

/// History data must be fetched on first app launch / after switching accounts
class HistoryEventTaskManager: NSObject {
    typealias TasksResult = [HistoryEventTaskType: HistoryEventTaskResult]
    private var tasks: [(HistoryEventTaskType, HistoryEventTaskProtocol)] = []
    private var historyEventEnvironment: HistoryEventEnvironment?

    private let sequencer: [HistoryEventTaskType] = [
        // API encryption and decryption both need the bot's genkey, so bot-related tasks must come first
        .bot,
        .groupUpgrade,
        .userMetadata,
        .group,
        .channel,
        .contactRelationship,
        .chatExtAttrSent,
        // When the previous task finishes, the manager waits for the 39302 handler to complete, then runs the local DM Chat consistency repair.
        .repairDMChat,
        .addChatOfMe,
        .burnAfterReadTTL,
        // .messages,
        .initializeSince
    ]

    private let lock = NSLock()
    private var _isRunning = false
    private var isRunning: Bool {
        get {
            lock.lock()
            defer {
                lock.unlock()
            }
            return _isRunning
        }
        set {
            lock.lock()
            defer {
                lock.unlock()
            }
            _isRunning = newValue
        }
    }

    // MARK: - Public

    public weak var delegate: HistoryEventTaskManagerDelegate?

    func startTasks() async throws -> TasksResult {
        if isRunning {
            throw HistoryEventTaskError.alreadyRunning
        }
        var tasksResult: TasksResult = [:]
        isRunning = true
        for (type, task) in tasks {
            if task.shouldSkip(from: from) {
                task.finish()
                continue
            }
            if task.alreadyFetched {
                try delegate?.taskDidFinish(type: type, result: .fetchSucceed(nil))
                continue
            }
            let result = await task.runTask()
            tasksResult[type] = result
            // Wait until all events of the previous task are processed before continuing to the next task
            waitingForRelayEventHandler()
            try delegate?.taskDidFinish(type: type, result: result)
        }
        // mark sure all event hander has finish
        // Wait for the handler to process all events
        waitingForRelayEventHandler()

        isRunning = false
        return tasksResult
    }

    // MARK: - Private

    let keyPair: KeyPair
    let from: TaskStartedFrom
    init(keyPair: KeyPair, from: TaskStartedFrom) throws {
        self.keyPair = keyPair
        self.from = from
        super.init()
        configEnvBeforeStart()
        buildTasks()
    }

    deinit {
        clearEnvAfterFinish()
    }

    private func configEnvBeforeStart() {
        historyEventEnvironment = HistoryEventEnvironment(keyPair: keyPair)
        historyEventEnvironment?.start()
    }

    private func clearEnvAfterFinish() {
        historyEventEnvironment?.stop()
        historyEventEnvironment = nil
        delegate = nil
    }

    private func buildTasks() {
        sequencer.forEach { type in
            let taskClass = type.task
            let task = taskClass.init(keyPair: keyPair)
            tasks.append((type, task))
        }
    }

    private func waitingForRelayEventHandler() {
        relayEventHandlerGroup.wait()
    }
}
