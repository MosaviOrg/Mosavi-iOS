//
//  ChatMsgSendService+Observer.swift
//  MOSS
//

import Foundation

extension ChatMsgSendService {

    internal func addObserver() {
        NotificationCenter.default.addObserver(self, selector: #selector(messageDidDeleted(_:)), name: .MessageDidDeleted, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(chatDidBlockedFromOther(_:)), name: .ContactRelationShipDidUpserted, object: nil)
    }

    /// Deletes a message
    /// Checks whether it is a message being sent; if so, removes it from the sending list
    /// and cancels the corresponding task
    @objc private func messageDidDeleted(_ notification: Notification) {
        guard let messageID: String = notification.object as? String else {
            return
        }
        cancelTask(eventId: messageID)
    }

    /// The user relationship changed: re-query the relationship and update
    @objc private func chatDidBlockedFromOther(_ notification: Notification) {
        guard let counterpartPubkey = notification.object as? String else {
            return
        }
        updateRelationship(counterpartPubkey)
    }

}
