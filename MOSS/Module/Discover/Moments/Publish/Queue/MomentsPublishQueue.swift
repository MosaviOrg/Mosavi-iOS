//
//  MomentsPublishQueue.swift
//  MOSS
//

import MossClientDB
import Foundation

class MomentsPublishQueue: OperationQueue, @unchecked Sendable {
    // Stores all tasks; thread-safe
    private var allTasks: [MomentsPublishTask] = []
    private let allTasksLock = NSLock()

    deinit {
        cancelAllTasks()
        MMILog("MomentsPublishQueue deinit")
    }

    override init() {
        super.init()
        name = "moments.publish.queue"
        maxConcurrentOperationCount = 1 // serial execution
        qualityOfService = .userInitiated
        isSuspended = false
    }

    // MARK: - Public

    // Add a task to the queue
    @discardableResult
    func enqueue(
        entity: LocalPostEntity,
        services: MomentsPublishTask.Services,
        completion: MomentsPublishTask.CompletionHandler? = nil
    ) -> MomentsPublishTask {
        MMILog("MomentsPublishQueue enqueue task for localPostID: \(entity.localPostID)")
        let task = MomentsPublishTask(
            entity: entity,
            services: services,
            onCompletion: { [weak self] entity, result in
                completion?(entity, result)
                guard let self = self else { return }
                switch result {
                case .success(let post):
                    MMILog("MomentsPublishQueue publish task success for localPostID: \(entity.localPostID) with postID: \(post.postId)")
                    // Remove the task on success
                    self.removeTask(for: entity.localPostID)
                    // Publish succeeded; the LocalPost has been deleted from the database
                    // post is the post published to the server and has been inserted into the database
                case .failure(let error):
                    MMELog("MomentsPublishQueue publish task failed for localPostID: \(entity.localPostID), error: \(error)")
                    // Publish failed; the LocalPost error data has been updated and synced to the database
                    // and the failed Task remains in the publishQueue allTasks array
                }
            }
        )
        addOperation(task)
        addTask(task)
        return task
    }

    /// Get all tasks
    func allPublishTasks() -> [MomentsPublishTask] {
        allTasksLock.lock()
        let tasks = allTasks
        allTasksLock.unlock()
        return tasks
    }

    /// Retries the task with the given `localPostID`
    /// Returns false if the task does not exist or has not failed.
    @discardableResult
    func retryTask(for localPostID: String) -> Bool {
        MMILog("MomentsPublishQueue retry task for localPostID: \(localPostID)")
        guard let task = failedTask(for: localPostID) else {
            MMILog("MomentsPublishQueue no failed task found to retry for localPostID: \(localPostID)")
            return false
        }

        // Create a new task and add it to the queue
        let newTask = MomentsPublishTask(entity: task.entity, services: task.services, onCompletion: task.onCompletion)
        addOperation(newTask)
        addTask(newTask)
        MMILog("MomentsPublishQueue retry task enqueued for localPostID: \(localPostID)")
        return true
    }

    /// Cancel a task by its local post identifier. Returns true if a task was found and cancelled.
    @discardableResult
    func cancelTask(for localPostID: String) -> Bool {
        MMILog("MomentsPublishQueue cancel task for localPostID: \(localPostID)")
        guard let task = findTask(for: localPostID) else {
            MMELog("MomentsPublishQueue no task found to cancel for localPostID: \(localPostID)")
            return false
        }

        task.cancel()
        removeTask(for: localPostID)
        MMILog("MomentsPublishQueue task cancelled for localPostID: \(localPostID)")
        return true
    }

    /// Cancel all publish tasks in the queue (including pending ones).
    func cancelAllTasks() {
        allTasksLock.lock()
        MMILog("MomentsPublishQueue cancelling all tasks, count: \(allTasks.count)")
        allTasks.forEach { $0.cancel() }
        allTasks.removeAll()
        allTasksLock.unlock()
    }

    /// Check if a task with the given local post identifier is already in the queue.
    func isTaskInQueue(for localPostID: String) -> Bool {
        return findTask(for: localPostID) != nil
    }

    // MARK: - Private

    private func addTask(_ task: MomentsPublishTask) {
        allTasksLock.lock()
        allTasks.append(task)
        allTasksLock.unlock()
    }

    private func removeTask(for localPostID: String) {
        allTasksLock.lock()
        allTasks.removeAll { $0.entity.localPostID == localPostID }
        allTasksLock.unlock()
    }

    private func findTask(for localPostID: String) -> MomentsPublishTask? {
        allTasksLock.lock()
        let task = allTasks.first { $0.entity.localPostID == localPostID }
        allTasksLock.unlock()
        return task
    }

    /// Finds failed tasks (including completed or cancelled ones)
    private func failedTask(for localPostID: String) -> MomentsPublishTask? {
        allTasksLock.lock()
        let task = allTasks.first {
            $0.entity.localPostID == localPostID && ($0.isFinished || $0.isCancelled)
        }
        allTasksLock.unlock()
        return task
    }

    /// Returns all in-flight publish tasks in the queue.
    private func activeTasks() -> [MomentsPublishTask] {
        allTasksLock.lock()
        let tasks = allTasks.filter { !$0.isFinished && !$0.isCancelled }
        allTasksLock.unlock()
        return tasks
    }
}
