//
//  ChatBurnAfterReadService+LastMsg.swift
//  MOSS
//

extension ChatBurnAfterReadService {
    func addRefreshTime(_ time: Int64, for chatID: String) {
        /// Stores the burnAt time of all messages, deduplicated and sorted ascending
        queue.async { [weak self] in
            guard let self else { return }
            var data = self.refreshTimes
            data = data.filter {
                // Keep the last entry for the same chatID, and keep only one for the same time
                if $0.chatID == chatID || $0.burnAt == time {
                    return false
                }
                return true
            }
            data.append((chatID, time))
            data.sort {
                $0.burnAt < $1.burnAt
            }
            self.refreshTimes = data
            // Start the timer
            self.startTimerIfNeeded()
        }
    }

    func clearRefreshTime(for chatID: String) {
        queue.async { [weak self] in
            guard let self else { return }
            self.refreshTimes = self.refreshTimes.filter { $0.chatID != chatID }
        }
    }

    internal func clearTimer() {
        refreshTimer?.cancel()
        refreshTimer = nil
    }

    /// Starts the timer if it is not running
    private func startTimerIfNeeded() {
        guard refreshTimer == nil else { return }

        let timer = DispatchSource.makeTimerSource()
        timer.schedule(deadline: .now(), repeating: 1)
        timer.setEventHandler { [weak self] in
            self?.refreshChat()
        }
        timer.resume()
        refreshTimer = timer
    }

    private func refreshChat() {
        queue.async { [weak self] in
            guard let self, let nextRefreshTime = refreshTimes.first?.burnAt else {
                // No next time; stop the timer
                self?.clearTimer()
                return
            }

            let currentTime = Int64(Date().currentTimestamp)
            if currentTime > nextRefreshTime {
                // Remove the earliest refresh time
                refreshTimes.removeFirst()
                // Refresh the chat list to update lastMessage
                NotificationCenter.default.post(name: .ChatDidUpserted, object: nil)
            }
        }
    }
}
