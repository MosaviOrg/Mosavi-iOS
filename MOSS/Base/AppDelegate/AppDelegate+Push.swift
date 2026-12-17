//
//  AppDelegate+Push.swift
//  MOSS
//

import Foundation
import FirebaseCore
import FirebaseMessaging
import UserNotifications
import MossKit

extension AppDelegate: UNUserNotificationCenterDelegate {
    // handle notification when app is in the background
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let userInfo = response.notification.request.content.userInfo
        pushNotificationPage(userInfo: userInfo)
        completionHandler()
    }
}

extension AppDelegate {
    func initFirebaseSDK() {
        // GoogleService-Info.plist is not committed; without it Firebase and push registration are disabled.
        guard Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist") != nil else {
            APPILog("GoogleService-Info.plist not found, skipping Firebase setup")
            return
        }
        FirebaseApp.configure()
    }

    /// Request Push notification auth
    func requestPushAuth(application: UIApplication) {
        Task {
            UNUserNotificationCenter.current().delegate = self
            let center = UNUserNotificationCenter.current()
            let settings = await center.notificationSettings()
            if settings.authorizationStatus == .notDetermined {
                let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
                let result = try? await center.requestAuthorization(options: authOptions)
                APPILog("requestAuthorization result: \(String(describing: result))")
            }
            DispatchQueue.asyncMain {
                application.registerForRemoteNotifications()
            }
        }
    }

    func upsertTokens() {
        if let keyPair = AccountServiceInstance()?.keyPair {
            PushService.upsertTokens(keyPair: keyPair)
        }
    }

    func handleLaunchPush(launchOptions: [UIApplication.LaunchOptionsKey: Any]?) {
        guard let remoteNotification = launchOptions?[.remoteNotification] as? [AnyHashable: Any] else {
            return
        }
        pushNotificationPage(userInfo: remoteNotification)
    }

    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        let token = deviceToken.hexString
#if DEBUG
        APPILog("didRegisterForRemoteNotificationsWithDeviceToken: \(token)")
#else
        APPILog("didRegisterForRemoteNotificationsWithDeviceToken")
#endif
        guard FirebaseApp.app() != nil else {
            return
        }
        Messaging.messaging().apnsToken = deviceToken
        upsertTokens()
    }

    // MARK: - Private

    private func pushNotificationPage(userInfo: [AnyHashable: Any]) {
        let chatTypeRawValue = userInfo["chatType"] as? Int ?? 0
        let chatType = PushChatType.init(rawValue: chatTypeRawValue)
        logPushInfo(userInfo)
        switch chatType {
        case .dm:
            pushDMNotificationPage(userInfo: userInfo)
        case .group:
            pushGroupNotificationPage(userInfo: userInfo)
        case .channel:
            pushChannelNotificationPage(userInfo: userInfo)
        case .team, .groupNotification, .channelNotification:
            pushNotificationChatPage(userInfo: userInfo)
        case nil:
            break
        }
    }

    private func logPushInfo(_ userInfo: [AnyHashable: Any]) {
        let chatType = userInfo["chatType"] ?? "nil"
        let msgType = userInfo["msgType"] ?? "nil"
        let kind = userInfo["kind"] ?? "nil"
        let chatId = userInfo["chatId"] ?? "nil"
        let eventId = userInfo["eventId"] ?? "nil"

        APPILog("pushNotificationPage chatType: \(chatType), msgType: \(msgType), kind: \(kind), " + "chatId: \(chatId), eventId: \(eventId)")
    }

    private func pushDMNotificationPage(userInfo: [AnyHashable: Any]) {
        guard let chatId = userInfo["chatId"] as? String else {
            return
        }
        let msgTypeRawValue = userInfo["msgType"] as? Int ?? 0
        let msgType: PushMessageType? = .init(rawValue: msgTypeRawValue)
        DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(250)) {
            switch msgType {
            case .sendRequest:
                ContactServiceInstance()?.pushContactProfile(with: chatId)
            default:
                // 1.0.0 Not action like as wechat
//                ChatServiceInstance()?.pushChatMessage(config: config)
                break
            }
        }
    }

    private func pushGroupNotificationPage(userInfo: [AnyHashable: Any]) {}

    private func pushChannelNotificationPage(userInfo: [AnyHashable: Any]) {}

    private func pushNotificationChatPage(userInfo: [AnyHashable: Any]) {
        guard let chatId = userInfo["chatId"] as? String, chatId.count > 0 else {
            return
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(250)) {
            let config = PushMessageConfiguration(chatId: chatId)
            ChatServiceInstance()?.pushChatMessage(config: config)
        }
    }
}
