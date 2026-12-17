//
//  AppRootViewController+DB.swift
//  MOSS
//

import MossClientDB
import MossClientRelay
import Foundation
import MossNostrKit

extension AppRootViewController {

    /// Refresh Database config
    /// - Parameters:
    ///   - old: old account ``KeyPair``
    ///   - new: new account ``KeyPair``
    func configDatabase(old: KeyPair? = nil, new: KeyPair? = nil) {
        if old != nil {
            // cancel pending fetch queue tasks before release database
            RelayEnvironment.clearFetchQueues()
            // release old account database
            userDatabaseHelper.clear()
        }
        if let new {
            // initialize new account database
            userDatabaseHelper.initialize(pubkey: new.publicKeyHex, privateKey: new.privateKeyHex)
            userDatabaseHelper.createTables()
            updatePendingMsgState()
        }
    }

    /// Reset msg state from pending to failed
    private func updatePendingMsgState() {
        let pendingMsgs = MessageOpr.shared.getAllPendingMsg()
        pendingMsgs.forEach { entity in
            try? MessageOpr.shared.updateState(id: entity.id, state: .failed)
        }
    }
}
