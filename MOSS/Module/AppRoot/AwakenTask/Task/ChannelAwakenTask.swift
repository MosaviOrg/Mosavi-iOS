//
//  ChannelAwakenTask.swift
//  MOSS
//

import MossNostrKit

/// Channel awaken task
/// Syncs my channel list on foreground/background switches to fill in multi-device changes.
class ChannelAwakenTask: AwakenTaskProtocol {
    var name: AwakenTaskName = .ChannelTask

    let keyPair: KeyPair
    required init(keyPair: KeyPair) {
        self.keyPair = keyPair
    }

    func runTask() async -> Any? {
        do {
            try await ChatServiceInstance()?.runChannelAwakenTask()
            return nil
        } catch {
            APPELog("ChannelAwakenTask runTask error: \(error)")
            return nil
        }
    }
}
