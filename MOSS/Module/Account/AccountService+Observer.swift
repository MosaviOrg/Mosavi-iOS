//
//  AccountService+Observer.swift
//  MOSS
//

import Foundation
import MossClientRelay
import MossNostrKit

// MARK: - Observer

extension AccountService {

    /// Observes Relay Metadata events and refreshes the current account's runtime cache.
    func observeRelayUserMetadataDidUpdate() {
        guard relayUserMetadataDidUpdateObserver == nil else {
            return
        }
        relayUserMetadataDidUpdateObserver = NotificationCenter.default.addObserver(
            forName: .RelayUserMetadataDidUpdate,
            object: nil,
            queue: nil
        ) { [weak self] notification in
            self?.handleRelayUserMetadataDidUpdate(notification)
        }
    }

    private func handleRelayUserMetadataDidUpdate(_ notification: Notification) {
        guard let metadata = notification.object as? UserMetadata,
              let pubkey = metadata.pubkey else {
            return
        }

        DispatchQueue.asyncMain { [weak self] in
            guard let self,
                  pubkey == self.loginUserAccount?.keyPair?.publicKeyHex else {
                return
            }
            guard let createdAt = metadata.createdAt else {
                return
            }
            let latestCreatedAt = self.loginUserAccount?.metadata?.createdAt ?? .min
            guard createdAt > latestCreatedAt else {
                return
            }
            self._updateUserMetadata(metadata: metadata)
        }
    }
}
