//
//  BurnAfterReadTask.swift
//  MOSS
//

import MossNostrKit

/// Handling related to burn-after-reading messages
class BurnAfterReadTask: AwakenTaskProtocol {
    let keyPair: KeyPair

    required init(keyPair: KeyPair) {
        self.keyPair = keyPair
    }

    let name: AwakenTaskName = .BurnAfterReadTask

    func runTask() async -> Any? {
        // Retry open requests
        await ChatServiceInstance()?.retryBurnAfterReadRequest()
        // Delete expired messages
        await ChatServiceInstance()?.purgeExpiredBARMessages()
        // Delete messages expired for 30 days
        await ChatServiceInstance()?.purgeStaleUnreadBARMessages()
        return nil
    }
}
