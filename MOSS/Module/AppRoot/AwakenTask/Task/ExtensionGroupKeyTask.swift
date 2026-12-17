//
//  ExtensionGroupKeyTask.swift
//  MOSS
//

import MossClientDB
import Foundation
import MossNostrKit

/// Syncs GroupKey between the main app and the extension
class ExtensionGroupKeyTask: AwakenTaskProtocol {
    required init(keyPair: KeyPair) {
        // do nothing
    }
    let name: AwakenTaskName = .ExtensionGroupKeyTask

    func runTask() -> Any? {
        syncGroupKey()
        return nil
    }

    func syncGroupKey() {
        // 1. Get the latest GroupKey in the extension
        let lastGenkey = ExtensionGroupkeyOpr.shared.findLast()
        let insertedAt = lastGenkey?.insertedAt ?? 0
        // 2. Get GroupKeys in the main app with insertedAt greater than or equal to that
        let groupKeyEntitys = GroupKeyOpr.shared.findKeyList(since: insertedAt)
        // 3. Write to the extension
        let exGroupKeys = groupKeyEntitys.map { groupKeyEntity -> ExtensionGroupkey in
            return ExtensionGroupkey(
                id: groupKeyEntity.id,
                pubkey: groupKeyEntity.pubkey,
                privkey: groupKeyEntity.privkey,
                ver: groupKeyEntity.ver,
                insertedAt: groupKeyEntity.insertedAt
            )
        }
        ExtensionGroupkeyOpr.shared.insert(keys: exGroupKeys)
    }
}
