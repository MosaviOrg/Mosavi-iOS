//
//  AppDelegate+Relay.swift
//  MOSS
//

import Foundation
import MossClientCore
import MossClientRelay

extension AppDelegate {
    func configureRelayEnvironment() {
        RelayEnvironment.configure(bridgeDelegate: self)
        RelayEnvironment.configure(
            configuration: RelayEnvironment.Configuration(
                voiceCallMsgServerPubkey: AppConfig.shared.relayServiceServerPubkey,
                batchChatFetchLimit: AppSettings.Chat.batchChatFetchLimit,
                batchChatFetchConcurrentCount: AppSettings.Chat.batchChatFetchConcurrentCount,
                maxBARMessageExpiredTime: AppSettings.Chat.maxBARMessageExpiredTime
            )
        )
        configureMessageVersionResolver()
    }

    private func configureMessageVersionResolver() {
        let resourceName = "message_version_rules_prod"
        let decryptKey = AppConfig.shared.messageVersionRulesDecryptKey
        // Without a decryption key the rules file cannot be parsed; use the default config directly.
        guard !decryptKey.isEmpty else {
            MSLogger.info("MessageVersionResolver: decrypt key is not configured, using fallback config")
            return
        }

        do {
            guard let url = Bundle.main.url(forResource: resourceName, withExtension: "txt") else {
                throw NSError(
                    domain: "MessageVersionResolver",
                    code: 1000,
                    userInfo: [NSLocalizedDescriptionKey: "\(resourceName).txt not found in bundle"]
                )
            }
            // Without a rules API the build skips the download and bundles an empty file; use the default config.
            let fileSize = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
            guard fileSize > 0 else {
                MSLogger.info("MessageVersionResolver: \(resourceName).txt is empty, using fallback config")
                return
            }
            try MessageVersionResolver.shared.loadConfig(
                at: url,
                decryptKey: decryptKey
            )
        } catch {
            let message = "Failed to load \(resourceName).txt: \(error)"
            MSLogger.error(message)
#if DEBUG
            assertionFailure(message)
#endif
        }
    }
}

extension AppDelegate: RelayEnvironmentBridgeDelegate {
    // MARK: - Runtime State

    var relayEnvironmentCurrentTimestamp: Int64 {
        return Int64(AppDelegate.currentTimestamp)
    }

    var relayEnvironmentEventFetchMode: RelayEventFetchMode {
        switch AppSettings.App.eventFetchMode {
        case "relay":
            return .relay
        default:
            return .api
        }
    }
}
