//
//  AppRootViewController+Push.swift
//  MOSS
//

import Foundation
import FirebaseCore
import FirebaseMessaging
import MossNostrKit

extension AppRootViewController {

    /// Refresh Firebase config
    /// - Parameters:
    ///   - old: old account ``KeyPair``
    ///   - new: new account ``KeyPair``
    func configFirebase(old: KeyPair? = nil, new: KeyPair? = nil) {
        if FirebaseApp.app() != nil {
            Messaging.messaging().delegate = self
        }
        if old != nil {
            clearBadgeCount()
        }
        if let new {
            PushService.upsertTokens(keyPair: new)
        }
    }

    private func clearBadgeCount() {
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        if #available(iOS 16.0, *) {
            UNUserNotificationCenter.current().setBadgeCount(0)
        }
        UIApplication.shared.applicationIconBadgeNumber = 0
        extensionService.appBadgeCount = 0
    }
}

extension AppRootViewController: MessagingDelegate {
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        let tokenPrefix = fcmToken.map { String($0.prefix(4)) } ?? "nil"
        APPILog("FCM identifier prefix: \(tokenPrefix)")
        // Refresh tokens if user login
        if let keyPair = AccountServiceInstance()?.keyPair {
            PushService.upsertTokens(keyPair: keyPair)
        }
    }
}
