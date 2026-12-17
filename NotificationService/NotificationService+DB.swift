//
//  NotificationService+DB.swift
//  MOSS
//

import Foundation

extension NotificationService {
    func initDatabase() {
        guard let userPubkey = extensionService.userPubkey else {
            return
        }
        // Never rebuild an encrypted database here: the app may have it open. If it cannot be opened,
        // group messages are shown as generic notifications.
        extensionService.createDB(pubkey: userPubkey, recreateUnreadable: false)
    }
}
