//
//  AddChatOfMeTask.swift
//  MOSS
//

import MossClientDB
import MossClientRelay
import Foundation
import MossKit
import MossNostrKit

/// Adds myself to the chat list and the contact list
class AddChatOfMeTask: HistoryEventTaskProtocol {
    static var alreadyFetched: Bool = false
    private var keyPair: KeyPair

    required init(keyPair: KeyPair) {
        self.keyPair = keyPair
    }

    func runTask() async -> HistoryEventTaskResult {
        try? addChatOfMe()
        return .fetchSucceed(nil)
    }

    /// Always returns false; never skipped
    func shouldSkip(from: TaskStartedFrom) -> Bool {
        return false
    }

    func finish() {
        // do nothing
    }

    /// Adds my own chat
    private func addChatOfMe() throws {
        let myPubkey = keyPair.publicKeyHex

        // Add "me" to the contact list
        let contact = ContactOpr.shared.find(pubkey: myPubkey)
        if contact == nil {
            // If it does not exist, insert a record
            try? ContactOpr.shared.insert(pubkey: myPubkey, type: .moss, isNotify: false)
        }

        // Add "me" to the chat list
        let chat = ChatOpr.shared.find(id: myPubkey)
        if chat == nil {
            // If it does not exist, insert a record
            let extAttr = ChatExtAttr(
                type: ChatType.dm.rawValue
            )
            try? ChatOpr.shared.insert(id: myPubkey, attr: extAttr, createdAt: Int64(Date().currentTimestamp), isNotify: false)
        }
    }
}
