//
//  AppRootViewController+Socket.swift
//  MOSS
//

import Foundation
import MossClientCore
import MossClientNet
import MossClientRelay
import MossNostrKit

extension AppRootViewController {

    /// Configures the Gateway runtime for the current login state. Order matters:
    /// 1. GatewayEnvironment creates the GatewayWebSocket and the internal connection controller
    /// 2. RelayClient binds the relay protocol layer
    /// 3. Create the Relay FetchQueue for the current account
    /// 4. AppRoot creates AwakenTasksManager and starts observing relay state
    /// 5. NewCallService reuses the same GatewayWebSocket
    /// 6. GatewayEnvironment triggers the first physical connection
    func configSocket(old: KeyPair? = nil, new: KeyPair? = nil) {
        if old != nil {
            clearSocketEnvironment()
        }

        if let new {
            do {
                let environment = try GatewayEnvironment(keyPair: new)
                gatewayEnvironment = environment
                environment.start(reason: .sdkStart)
                configureRelayClient(keyPair: new)
                RelayEnvironment.configureFetchQueues(keyPair: new)
                configureAwakenTasksManager(keyPair: new)
                configureChatCall(keyPair: new)
                environment.connectIfNeeded(reason: .sdkStart)
            } catch {
                MSLogger.error("AppRootViewController configSocket error: \(error)", category: .network)
                gatewayEnvironment = nil
                configureChatCall(keyPair: nil)
            }
        } else if old == nil {
            configureChatCall(keyPair: nil)
        }
    }

    private func clearSocketEnvironment() {
        clearAwakenTasksManager()
        configureChatCall(keyPair: nil)

        RelayManageServiceInstance()?.clearRelayList()
        RelayClient.end()
        gatewayEnvironment?.stop(reason: .logout)
        gatewayEnvironment = nil
    }

    private func configureRelayClient(keyPair: KeyPair) {
        RelayManageServiceInstance()?.configRelayList()

        RelayClient.config(
            .config()
                .with(keyPair: keyPair)
        )
        RelayClient.start()
    }

    private func configureAwakenTasksManager(keyPair: KeyPair) {
        clearAwakenTasksManager()
        guard RelayClient.relayPool != nil else {
            MSLogger.error("AppRootViewController configureAwakenTasksManager missing relayPool", category: .relay)
            return
        }
        awakenTasksManager = AwakenTasksManager(keyPair: keyPair)
    }

    private func clearAwakenTasksManager() {
        awakenTasksManager?.cancelAllTasks()
        awakenTasksManager = nil
    }

    private func configureChatCall(keyPair: KeyPair?) {
        // The call protocol instance is provided by NewCallService; here we only sync the current account identity.
        ChatCallServiceInstance.configureCallService(keyPair: keyPair, deviceID: AppTool.deviceID)
    }
}
