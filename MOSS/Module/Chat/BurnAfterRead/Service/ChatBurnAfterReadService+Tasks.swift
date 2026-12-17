//
//  ChatBurnAfterReadService+Tasks.swift
//  MOSS
//

import MossClientDB

extension ChatBurnAfterReadService {

    /// Retries burn-after-reading requests and loops over burn-after-reading messages
    func retryBurnAfterReadRequest() async {
        // Process burn-after-reading messages
        do {
            var shouldContinue = true
            while shouldContinue {
                let done = try await _retryBurnAfterReadRequest()
                shouldContinue = !done
                // Wait a while before continuing
                try await Task.sleep(nanoseconds: 100_000_000)  // 0.1 seconds
                try Task.checkCancellation()
            }
        } catch {
            ChatELog("BurnAfterReadTask retry BurnAfterRead Request error: \(error)")
        }
    }

    func purgeExpiredBARMessages() async {
        do {
            var shouldContinue = true
            while shouldContinue {
                let done = _purgeExpiredBARMessages()
                shouldContinue = !done
                try await Task.sleep(nanoseconds: 100_000_000)  // 0.1 seconds
                try Task.checkCancellation()
            }
        } catch {
            // do nothing
        }
    }

    func purgeStaleUnreadBARMessages() async {
        do {
            var shouldContinue = true
            while shouldContinue {
                let done = _purgeStaleUnreadBARMessages()
                shouldContinue = !done
                try await Task.sleep(nanoseconds: 100_000_000)  // 0.1 seconds
                try Task.checkCancellation()
            }
        } catch {
            // do nothing
        }
    }

    // MARK: - Private Methods

    /// Deletes expired messages and their indexes
    /// - Returns: Whether all tasks are done; true means no tasks left and recursion ends, false means more tasks remain
    private func _purgeExpiredBARMessages() -> Bool {
        // Delete expired messages
        let expiredMessages = messageOpr.findExpiredBARMessages()
        if expiredMessages.isEmpty {
            ChatILog("BurnAfterReadService no expired messages to delete")
            return true
        }
        let ids = expiredMessages.map { $0.id }
        messageOpr.delete(ids: ids)
        ChatILog("BurnAfterReadService deleted expired messages count: \(ids.count)")
        return false
    }

    /// - Returns: Whether all tasks are done; true means no tasks left and recursion ends, false means more tasks remain
    private func _purgeStaleUnreadBARMessages() -> Bool {
        // Delete messages older than 30 days
        let maxExpiredTime = AppSettings.Chat.maxBARMessageExpiredTime
        let expiredMessages = messageOpr.findStaleUnreadBARMessages(olderThanSeconds: maxExpiredTime)
        if expiredMessages.isEmpty {
            // No expired messages; return directly
            ChatILog("BurnAfterReadService no expired 30 days messages to delete")
            return true
        }
        let ids = expiredMessages.map { $0.id }
        messageOpr.delete(ids: ids)
        ChatILog("BurnAfterReadService deleted stale unread messages count: \(ids.count)")
        return false
    }

    /// Retries burn-after-reading requests
    /// - Returns: Whether all tasks are done; true means no tasks left and recursion ends, false means more tasks remain
    private func _retryBurnAfterReadRequest() async throws -> Bool {
        let tasksData = tasksOpr.list(type: .syncBAR, limit: 10)
        if tasksData.isEmpty {
            // No tasks; return directly
            ChatILog("BurnAfterReadService no syncBAR tasks to retry")
            return true
        }
        // Store task parameters, used for deduplication
        let tasksParams: [String: Int64] = mergeTasksParams(tasksData)
        ChatILog("BurnAfterReadService retry syncBAR messages count: \(tasksParams.count)")
        try await sendBurnAfterReadTasksRequest(params: tasksParams)
        try Task.checkCancellation()
        // Request finished; delete the task
        finishTasks(tasksData)
        ChatILog("BurnAfterReadService finished syncBAR messages count: \(tasksParams.count)")
        return false
    }

    /// Merges multiple task parameters
    private func mergeTasksParams(_ tasks: [TasksEntity]) -> [String: Int64] {
        var mergedParams: [String: Int64] = [:]
        for task in tasks {
            if let data = try? task.params.parse(to: [BurnAfterReadParameters].self) {
                for item in data {
                    mergedParams[item.id] = item.burnAt
                }
            }
        }
        return mergedParams
    }

    private func sendBurnAfterReadTasksRequest(params: [String: Int64]) async throws {
        guard !params.isEmpty else {
            return
        }
        let _params = params.map { BurnAfterReadParameters(id: $0.key, burnAt: $0.value) }
        let responseData = try await apiService.readBARMessages(params: _params)
        for item in responseData {
            if let messageID = recordOpr.find(giftWrapId: item.id)?.rumorId {
                // item is group message
                updateMessageBurnAt(id: messageID, burnAt: item.burnAt, state: item.state)
            } else {
                updateMessageBurnAt(id: item.id, burnAt: item.burnAt, state: item.state)
            }
        }
    }

    /// Request finished; delete the task
    private func finishTasks(_ tasks: [TasksEntity]) {
        let ids = tasks.map { $0.id }
        try? tasksOpr.delete(ids: ids)
    }
}
