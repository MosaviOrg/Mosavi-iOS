//
//  ChatRootViewController+HistoryMsg.swift
//  MOSS
//

extension ChatRootViewController {
    func awakenStatusLinster() {
        if awakenStatus == .finish && isRunningToFinish {
            executeHistoryMessageTask()
        } else if awakenStatus == .networkError {
            // If AwakenTasks hits a network error or all relays are unavailable, mark the history message task as failed
            setFailedWhenNetworkError()
        }
    }

    func historyMessageTaskStatusLinster() {
        DispatchQueue.asyncMain {
            self.historyMessageLoadView.refreshUI(historyMessageTaskStatus: self.historyMessageTaskStatus)
        }
    }

    func executeHistoryMessageTask() {
        if FetchHistoryMessageManager.taskStatus() != .pending {
            // If the history message task is already running, do not run it again
            return
        }

        if awakenStatus != .finish {
            // If AwakenTasks has not finished, do not run the history message task
            return
        }

        if historyMessageManager == nil {
            guard let keyPair = AccountServiceInstance()?.keyPair else {
                return
            }
            historyMessageManager = FetchHistoryMessageManager(keyPair: keyPair)
        }
        historyMessageManager?.runTask()
    }

    /// When the network is unavailable and the task is pending, mark it as failed
    func setFailedWhenNetworkError() {
        if FetchHistoryMessageManager.taskStatus() == .pending {
            // If the task is pending, mark it as failed
            FetchHistoryMessageManager.taskFailed()
        }
    }

    func closeFailedView() {
        // Dismiss the load-failed view
        FetchHistoryMessageManager.taskCompleted()
    }

    func retryAction() {
        // Retry loading history messages
        FetchHistoryMessageManager.resetTaskStatus()
        executeHistoryMessageTask()
    }

    func clearTask() {
        // Clear the task
        historyMessageManager = nil
    }
}
