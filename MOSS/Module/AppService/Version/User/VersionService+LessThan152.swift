//
//  VersionService+LessThan152.swift
//  MOSS
//

import MossClientRelay
import MossNostrKit

extension VersionService {
    /// Added in 1.5.2; migration logic for versions below 1.5.2
    func performMigrationLessThan152Version(keyPair: KeyPair) {
        // Get the latest burn-after-reading settings of all chats (contact + group)
        DispatchQueue.global(qos: .utility).async {
            Task {
                let task = BurnAfterReadTTLEventTask(keyPair: keyPair)
                let result = await task.runTask()
                switch result {
                case .fetchFailed(let error):
                    APPELog("VersionService performMigrationLessThan152Version fetch failed: \(error)")
                case .fetchSucceed:
                    APPILog("VersionService performMigrationLessThan152Version fetch succeed")
                }
            }
        }
    }
}
