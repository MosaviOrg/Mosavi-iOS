//
//  ReSubscribeTask.swift
//  MOSS
//

import Foundation
import MossClientRelay
import MossNostrKit

/// Re-subscribe task
class ReSubscribeTask: AwakenTaskProtocol {
    required init(keyPair: KeyPair) {
        // do nothing
    }

    let name: AwakenTaskName = .ReSubscribeTask

    /// Re-subscribe to events starting from now
    func runTask() async -> Any? {
        // The end time for the events fetched by tasks is AwakenTasksManager.now
        // When re-subscribing, subscribe starting from AwakenTasksManager.now
        RelayClient.reSubscribeEvent()
    }
}
