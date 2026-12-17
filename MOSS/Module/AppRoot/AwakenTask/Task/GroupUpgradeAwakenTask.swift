//
//  GroupUpgradeAwakenTask.swift
//  MOSS
//

import MossNostrKit

/// Upgrades an old group to a new group. Runs on foreground/background switches to compensate for upgrade operations that may have failed.
/// Lowest priority; does not block the awaken task queue and runs in the background
class GroupUpgradeAwakenTask: AwakenTaskProtocol {
    var name: AwakenTaskName = .GroupUpgradeAwakenTask

    let keyPair: KeyPair
    required init(keyPair: KeyPair) {
        self.keyPair = keyPair
    }

    func runTask() -> Any? {
        Task {
            do {
                try await ChatServiceInstance()?.runGroupUpgradeTask(keyPair: keyPair)
            } catch {
                APPELog("<<GroupAwakenTask>> runTask error: \(error)")
            }
        }
        return nil
    }
}
