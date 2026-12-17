//
//  AwakenTasksManager+RelayState.swift
//  MOSS
//

import MossClientCore
import Combine
import Foundation
import MossClientRelay

extension AwakenTasksManager {
    /// Observes relay state changes and converts the connection state into the newest-event recovery task state.
    func observeRelayState() {
        guard relayStateListener == nil else { return }

        relayStateListener = RelayClient.relayStateChanged.sink { [weak self] relay in
            guard let self else { return }
            if relay.state == .connected {
                MSLogger.info("AwakenTasksManager relay: \(relay.url) connected.", category: .relay)
            }
            self.checkRelayPoolState()
        }
    }

    /// Checks relay state
    /// 1. Connected: set state to connected, cancel previous tasks and restart them
    /// 2. Connecting: set state to connecting and cancel previous tasks
    /// 3. Relays unavailable: set state to networkError and cancel previous tasks
    private func checkRelayPoolState() {
        guard let relayPool = RelayClient.relayPool else {
            MSLogger.error("AwakenTasksManager checkRelayPoolState error: relayPool is nil", category: .relay)
            return
        }
        let relayCount = relayPool.relayCount
        guard relayCount > 0 else {
            MSLogger.info("AwakenTasksManager checkRelayPoolState ignored: relayCount is 0", category: .relay)
            return
        }

        if relayPool.connectedRelayCount > 0 {
            // At least one relay connected; mark as connected
            handleRelayConnected()
        } else if relayPool.unavailableRelayCount == relayCount {
            // No relay can connect; mark as networkError
            handleRelayUnavailable()
        } else {
            // No relay connected yet and not all are unavailable; mark as connecting
            // This branch runs only when relayPool.connectedRelayCount == 0, so it never changes connected to connecting
            handleRelayConnecting()
        }
    }

    private func handleRelayConnected() {
        queue.async {
            // Prevents repeated state changes when multiple relays connect, which would rerun tasks.
            let status = self.publisher.newsetEventFetchStatus
            guard status != .connected && status != .running else {
                return
            }

            self.publisher.newsetEventFetchStatus = .connected
            // Relay is available again; cancel previous tasks and restart.
            self.cancelAllTasks()
            self.startTasks()
        }
    }

    private func handleRelayConnecting() {
        safeSetNewsetEventFetchStatus(.connecting)
        cancelAllTasks()
    }

    private func handleRelayUnavailable() {
        safeSetNewsetEventFetchStatus(.networkError)
        cancelAllTasks()
    }
}
