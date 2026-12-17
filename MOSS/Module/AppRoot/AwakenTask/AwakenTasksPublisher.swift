//
//  AwakenTasksPublisher.swift
//  MOSS
//

// MARK: - Publisher Protocol
/// Status publisher for fetching the newest events
class AwakenTasksPublisher {
    enum Status {
        /// All relays are connecting
        case connecting
        /// Some relays connected successfully
        case connected
        /// Task is running
        case running
        /// Task completed successfully
        case finish
        /// Network error, or all relays are unavailable
        case networkError
    }
    static private(set) var shared = AwakenTasksPublisher()

    let queue = DispatchQueue(label: "com.moss.awakenTasksPublisher", qos: .default)

    /// Whether the newest events are being fetched
    @Published public internal(set) var newsetEventFetchStatus: Status = .finish
    @Published public internal(set) var historyMessageTaskStatus: FetchHistoryMessageManager.TaskStatus = .completed

    static func resetStatus() {
        shared.newsetEventFetchStatus = .finish
        shared.historyMessageTaskStatus = .completed
    }

    func safeSetHistoryMessageTaskStatus(_ status: FetchHistoryMessageManager.TaskStatus) {
        queue.async {
            self.historyMessageTaskStatus = status
        }
    }
}
