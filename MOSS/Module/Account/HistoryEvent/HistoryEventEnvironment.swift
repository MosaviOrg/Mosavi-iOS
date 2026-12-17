//
//  HistoryEventEnvironment.swift
//  MOSS
//

import MossClientDB
import MossClientRelay
import MossNostrKit
import MossNostrKitRelay

/// Runtime environment of the login/sign-up history tasks.
///
/// Login/sign-up history tasks always fetch events through the API; they do not create a Gateway WSS or configure CommonRelayPool.
/// This only initializes the user database and starts the handlers needed to persist history events.
final class HistoryEventEnvironment {
    private let keyPair: KeyPair
    private var relayEventHandlerManager: RelayEventHandlerManager?

    init(keyPair: KeyPair) {
        self.keyPair = keyPair
    }

    func start() {
        userDatabaseHelper.initialize(pubkey: keyPair.publicKeyHex, privateKey: keyPair.privateKeyHex)
        userDatabaseHelper.createTables()

        RelayClient.config(
            .config()
                .with(keyPair: keyPair)
                .with(
                    startConfigSub: false,
                    startSub: false,
                    startHandler: false
                )
        )

        relayEventHandlerManager = RelayEventHandlerManager(keyPair: keyPair)
        relayEventHandlerManager?.startHandler()
    }

    func stop() {
        relayEventHandlerManager = nil
        userDatabaseHelper.clear()
        RelayClient.config?.reset()
    }
}
