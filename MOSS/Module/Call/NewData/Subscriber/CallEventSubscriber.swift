//
//  CallEventSubscriber.swift
//  MOSS
//

import Combine
import Foundation
import MossClientNet
import MossNostrKit

/// Subscribes to and parses downstream WebSocket messages of the call service.
@MainActor
final class CallEventSubscriber {
    /// Delegate that receives parsed call events.
    weak var delegate: CallEventSubscriberDelegate?

    /// The current call message subscription.
    private var cancellable: AnyCancellable?

    /// Starts subscribing to downstream call service messages; repeated calls do not create duplicate subscriptions.
    func start() {
        guard cancellable == nil else {
            return
        }
        cancellable = GatewayWebSocketPublisher.shared.callServicePublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] response in
                self?.handle(response)
            }
    }

    /// Stops the current account's subscription to downstream call service messages.
    func stop() {
        cancellable?.cancel()
        cancellable = nil
    }

    /// Parses the raw business data into events supported at the current stage, by cmd.
    private func handle(_ response: GatewayWebSocketResponseData) {
        do {
            guard let event = try decode(response) else {
                return
            }
            CallDLog("CallEventSubscriber received event: \(event)")
            switch event {
            case .incoming, .end, .groupBanner, .toast:
                delegate?.callEventSubscriber(self, didReceive: event)
            case .unknown(let command, _):
                CallDLog("CallEventSubscriber ignored unsupported command: \(command)")
            }
        } catch {
            let rawData = response.toString() ?? "nil"
            CallELog("CallEventSubscriber failed to decode response: \(rawData), error: \(error)")
        }
    }

    /// Chooses direct parsing or decryption with the current account key according to the encryption flag of the WebSocket data.
    private func decode(_ response: GatewayWebSocketResponseData) throws -> CallEventResponse? {
        if response.isEncrypted == false {
            return try response.parseData()
        }

        guard let keyPair = AccountServiceInstance()?.keyPair else {
            CallELog("CallEventSubscriber failed to decrypt response: missing account key pair")
            return nil
        }
        guard let pubkeyB = BotPubkeyCache.shared.getPubkey() else {
            CallELog("CallEventSubscriber failed to decrypt response: missing bot public key")
            return nil
        }

        return try response.decryptData(
            privateKeyA: keyPair.privateKeyHex,
            publicKeyB: pubkeyB
        )
    }
}
