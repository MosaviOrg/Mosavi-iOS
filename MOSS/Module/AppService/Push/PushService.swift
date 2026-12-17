//
//  PushService.swift
//  MOSS
//

import MossClientNet

import MossClientDB
import FirebaseCore
import FirebaseMessaging
import Foundation
import MossNostrKit

public class PushService {

    static var voipToken: String?

    /// Upsert new user tokens
    class func upsertTokens(keyPair: KeyPair) {
        guard FirebaseApp.app() != nil, let apnsToken = Messaging.messaging().apnsToken?.hexString else {
            return
        }
        var params = UpsertUserProfileParams(apnsToken: apnsToken)
        params.voipToken = voipToken

        Task {
            do {
                let apiService = MossApiService(keyPair: keyPair)
                try await apiService.upsertTokens(params: params)
                APPILog("PushService upsertTokens success for pubkey: \(keyPair.publicKeyHex)")
            } catch {
                APPELog("PushService upsertTokens failed: \(error)")
            }
        }
    }

    /// Delete old user tokens
    @MainActor
    class func deleteTokens(keyPair: KeyPair) async throws {
        let apnsToken = FirebaseApp.app() == nil ? nil : Messaging.messaging().apnsToken?.hexString
        var params = DeleteTokenParams(apnsToken: apnsToken)
        params.voipToken = voipToken

        let apiService = MossApiService(keyPair: keyPair)
        try await apiService.deleteTokens(params: params)
        APPILog("PushService deleteTokens success for pubkey: \(keyPair.publicKeyHex)")
    }

    /// Update mute notification settings
    class func upsertMute(keyPair: KeyPair, chatId: String, chatType: ChatType, isMute: Bool) {
        let params = PushMuteParams(chatType: chatType.rawValue, chatId: chatId, isMute: isMute)

        Task {
            do {
                let apiService = MossApiService(keyPair: keyPair)
                try await apiService.upsertMute(params: params)
            } catch {
                APPELog("PushService upsertMute failed: \(error)")
            }
        }
    }

    static func sendEventNotification(
        keyPair: KeyPair,
        chatID: String,
        chatType: ChatType,
        msgType: MessageType,
        event: NostrEvent,
        eventKind: EventKind? = nil,
        content: String
    ) {
        // No need to send push for self
        if keyPair.publicKeyHex == chatID {
            return
        }
        let extra = PushMessageExtra()
        var params = PushMessageParams(
            msgType: msgType.rawValue,
            chatType: chatType.rawValue,
            chatId: chatID,
            username: userName(for: keyPair),
            content: content,
            eventId: event.id,
            kind: eventKind?.rawValue ?? event.kind.rawValue,
            pubkey: keyPair.publicKeyHex,
            extra: extra.toJsonString()
        )
        switch chatType {
        case .group:
            params = params.appendGroupPushParams(groupID: chatID)
        case .channel:
            params = params.appendChannelPushParams(channelId: chatID)
        default:
            break
        }
        pushMessage(params: params, keyPair: keyPair)
    }

    // MARK: - Private

    static func pushMessage(params: PushMessageParams, keyPair: KeyPair) {
        Task {
            do {
                let apiService = MossApiService(keyPair: keyPair)
                try await apiService.pushNotification(params: params)
            } catch {
                APPELog("PushService pushMessage failed: \(error)")
            }
        }
    }

    static func userName(for keyPair: KeyPair) -> String {
        guard let userName = AccountServiceInstance()?.userAccount?.metadata?.userName else {
            return NostrUtils.shortenPubkey(keyPair.publicKeyHex)
        }
        return String(userName.prefix(32))
    }
}
