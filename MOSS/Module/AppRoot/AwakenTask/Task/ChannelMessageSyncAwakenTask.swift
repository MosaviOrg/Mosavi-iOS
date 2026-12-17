//
//  ChannelMessageSyncAwakenTask.swift
//  MOSS
//

import MossNostrKit

/// Channel message sync awaken task
/// Syncs the latest channel messages, server-side unread counts and sync cursors.
class ChannelMessageSyncAwakenTask: AwakenTaskProtocol {
    var name: AwakenTaskName = .ChannelMessageSyncTask

    let keyPair: KeyPair
    required init(keyPair: KeyPair) {
        self.keyPair = keyPair
    }

    func runTask() async -> Any? {
        do {
            try await ChatServiceInstance()?.runChannelMessageSyncTask()
        } catch {
            APPELog("ChannelMessageSyncAwakenTask runTask error: \(error)")
        }
        return nil
    }
}
