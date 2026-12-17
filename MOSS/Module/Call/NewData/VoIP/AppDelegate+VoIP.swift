//
//  AppDelegate+VoIP.swift
//  MOSS
//

import CallKit
import MossClientNet
import MossKit
import PushKit

extension AppDelegate: PKPushRegistryDelegate {

    /// Associated object key of the extension property.
    static var pushRegistryKey: UInt8 = 0
    /// Strongly holds the PushKit registration instance, keeping the token and incoming call callbacks available.
    var pushRegistry: PKPushRegistry? {
        get {
            let value = objc_getAssociatedObject(self, &Self.pushRegistryKey)
            return value as? PKPushRegistry
        }
        set {
            objc_setAssociatedObject(self, &Self.pushRegistryKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    /// Registers on the main queue, ensuring the CallKit report can be entered synchronously after an incoming call is received.
    func registerForVoIPPush() {
        pushRegistry = PKPushRegistry(queue: DispatchQueue.main)
        pushRegistry?.delegate = self
        pushRegistry?.desiredPushTypes = [.voIP]
    }

    /// Reuses the existing token cache and upload flow.
    func pushRegistry(_ registry: PKPushRegistry, didUpdate pushCredentials: PKPushCredentials, for type: PKPushType) {
        guard type == .voIP else {
            return
        }
        let token = pushCredentials.token.hexString
#if DEBUG
        APPILog("VoIP didUpdate Token: \(token)")
#else
        APPILog("VoIP didUpdate Token")
#endif
        PushService.voipToken = token
        upsertTokens()
    }

    /// Hands the incoming call data and completion to the call service.
    func pushRegistry(_ registry: PKPushRegistry, didReceiveIncomingPushWith payload: PKPushPayload, for type: PKPushType, completion: @escaping () -> Void) {
        guard type == .voIP, let service = NewCallService.shared else {
            completion()
            return
        }
        // Report to CallKit immediately, and call completion after the report finishes.
        service.receiveVoIPPush(dictionaryPayload: payload.dictionaryPayload, completion: completion)
    }

    /// Clears the cache when the system revokes the VoIP token, and notifies the server to delete the old token.
    func pushRegistry(_ registry: PKPushRegistry, didInvalidatePushTokenFor type: PKPushType) {
        guard type == .voIP else {
            return
        }
        let token = PushService.voipToken
        PushService.voipToken = nil
        guard let token, let keyPair = AccountServiceInstance()?.keyPair else {
            return
        }

        Task { @MainActor in
            do {
                let params = DeleteTokenParams(voipToken: token)
                let apiService = MossApiService(keyPair: keyPair)
                try await apiService.deleteTokens(params: params)
                APPILog("VoIP delete invalidated token success for pubkey: \(keyPair.publicKeyHex)")
            } catch {
                APPELog("VoIP delete invalidated token failed: \(error)")
            }
        }
    }
}
