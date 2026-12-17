//
//  QRCodeService.swift
//  MOSS
//

import MossClientUI
import MossClientCore
import MossClientNet

import MossClientDB
import Foundation
import MossKit
import MossNostrKit

var qrCodeService: QRCodeService? {
    return QRCodeServiceInstance() as? QRCodeService
}

class QRCodeService: MSService {}

// MARK: - Module Access

extension QRCodeService {
    func canHandleUserQRCode(code: String) -> Bool {
        return code.hasPrefix(Nostr.nostrPrefix)
    }

    func canHandleMossQRCode(code: String) -> Bool {
        return code.lowercased().hasPrefix(QRCODE_PREFIX.lowercased())
    }

    func handleUserQRCode(code: String) {
        var newCode = code
        if newCode.hasPrefix(Nostr.nostrPrefix) {
            newCode = String(newCode.dropFirst(Nostr.nostrPrefix.count))
        }
        var publicKey: PublicKey?
        if newCode.isValidNpub {
            publicKey = PublicKey(npub: newCode)
        } else if newCode.isValidPubkeyHex {
            publicKey = PublicKey(hex: newCode)
        }
        if let publicKey {
            ContactServiceInstance()?.pushContactProfile(with: publicKey.hex)
        }
    }

    func handleMossQRCode(code: String) {
        switch parseMossQRCodeRoute(code: code) {
        case .group(let queryDict):
            handleGroupQRCode(queryDict: queryDict, completion: nil)
        case .channel(let queryDict):
            handleChannelQRCode(queryDict: queryDict, onSuccess: nil, onFailure: nil)
        case .unknown:
            break
        }
    }

    func handleGroupQRCode(
        content: String,
        onSuccess: (() -> Void)?,
        onFailure: (() -> Void)?
    ) {
        guard case .group(let queryDict) = parseMossQRCodeRoute(code: content) else {
            onFailure?()
            return
        }
        handleGroupQRCode(queryDict: queryDict) { success in
            if success {
                onSuccess?()
            } else {
                onFailure?()
            }
        }
    }

    func handleChannelQRCode(
        content: String,
        onSuccess: (() -> Void)?,
        onFailure: (() -> Void)?
    ) {
        guard case .channel(let queryDict) = parseMossQRCodeRoute(code: content) else {
            onFailure?()
            return
        }
        handleChannelQRCode(
            queryDict: queryDict,
            onSuccess: onSuccess,
            onFailure: onFailure
        )
    }
}

// MARK: - Unrecognized QRCode

extension QRCodeService {
    @MainActor
    func handleUnrecognizedQRCodeContent(_ content: String) async -> Bool {
        guard let scheme = remotePreviewScheme(content: content) else {
            return false
        }

        let loadingView = MSAlert.loadingToast()
        loadingView.presentAlert()

        let result = await handleUnrecognizedMossQRCode(
            content: content,
            scheme: scheme
        )
        loadingView.dismissAlert()
        return result
    }

    func remotePreviewScheme(content: String) -> String? {
        guard let components = urlComponents(from: content),
              let scheme = components.scheme?.trimmed,
              scheme.isEmpty == false
        else {
            return nil
        }
        return scheme
    }

    @MainActor
    func handleUnrecognizedMossQRCode(
        content: String,
        scheme: String
    ) async -> Bool {
        guard await previewQRCodeScheme(scheme) else {
            return false
        }

        switch parseMossQRCodeRoute(code: content) {
        case .group(let queryDict):
            return await withCheckedContinuation { continuation in
                handleGroupQRCode(queryDict: queryDict) { success in
                    continuation.resume(returning: success)
                }
            }
        case .channel(let queryDict):
            return await withCheckedContinuation { continuation in
                handleChannelQRCode(
                    queryDict: queryDict,
                    onSuccess: {
                        continuation.resume(returning: true)
                    },
                    onFailure: {
                        continuation.resume(returning: false)
                    }
                )
            }
        case .unknown:
            return false
        }
    }

    @MainActor
    func previewQRCodeScheme(_ scheme: String) async -> Bool {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return false
        }

        do {
            let apiService = MossApiService(keyPair: keyPair)
            let params = QRCodePreviewRequestParams(scheme: scheme)
            try await apiService.previewQRCode(params: params)
            return true
        } catch {
            MSLogger.error("QRCodeService preview qrcode scheme failed, scheme: \(scheme), error: \(error)", category: .network)
            return false
        }
    }
}

// MARK: - Query Parsing

extension QRCodeService {
    /// Builds a name → value dictionary from QR code query items.
    ///
    /// Returns `nil` when a parameter name appears more than once. QR codes generated by the app never
    /// repeat a parameter, and group invites carry signed fields (`sig`, `sharedPubkey`), so an ambiguous
    /// code is rejected rather than resolved by picking one of the values. `Dictionary(uniqueKeysWithValues:)`
    /// must not be used here: it traps on duplicate keys, so a crafted QR code would crash the app (SEC-167).
    static func queryDictionary(from queryItems: [URLQueryItem]) -> [String: String?]? {
        var queryDict: [String: String?] = [:]
        for item in queryItems {
            guard queryDict.index(forKey: item.name) == nil else {
                return nil
            }
            // `updateValue` keeps a valueless parameter (`?flag`) as a `nil` entry; a subscript
            // assignment of `nil` would drop the key instead.
            queryDict.updateValue(item.value, forKey: item.name)
        }
        return queryDict
    }
}

// MARK: - Private

private extension QRCodeService {
    enum MossQRCodeRoute {
        case group(queryDict: [String: String?])
        case channel(queryDict: [String: String?])
        case unknown
    }

    func parseMossQRCodeRoute(code: String) -> MossQRCodeRoute {
        guard let components = urlComponents(from: code),
              let host = components.host?.trimmed.lowercased(),
              let queryItems = components.queryItems,
              let queryDict = Self.queryDictionary(from: queryItems)
        else {
            return .unknown
        }

        if host == QRCODE_GROUP_APPLY.lowercased() {
            return .group(queryDict: queryDict)
        }
        if host == QRCODE_CHANNEL_APPLY.lowercased() {
            return .channel(queryDict: queryDict)
        }
        return .unknown
    }

    func urlComponents(from content: String) -> URLComponents? {
        guard let encodedContent = content.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: encodedContent)
        else {
            return nil
        }
        return URLComponents(url: url, resolvingAgainstBaseURL: false)
    }

    func handleGroupQRCode(
        queryDict: [String: String?],
        completion: PushGroupApplyConfiguration.Completion?
    ) {
        // mosavi://group_apply?groupId=12345&adminPubkey=abcdef&name=MyGroup
        // &picture=http://example.com/pic.png&createdAt=123456"
        guard let groupId = queryDict.string(forKey: QRCODE_GROUP_Id) else {
            completion?(false)
            return
        }
        // Push group chat msg page if self already in this group
        guard GroupMemberOpr.shared.findSelf(groupId: groupId) == nil else {
            let config = PushMessageConfiguration(chatId: groupId)
            ChatServiceInstance()?.pushChatMessage(config: config)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                completion?(true)
            }
            return
        }
        let name = queryDict.string(forKey: QRCODE_GROUP_Name)
        var avatarURL: URL?
        if let picture = queryDict.string(forKey: QRCODE_GROUP_Picture) {
            avatarURL = URL(string: picture)
        }
        let createdAt = queryDict.int64(forKey: QRCODE_GROUP_CreatedAt)
        let sharePubkey = queryDict.string(forKey: QRCODE_GROUP_SharedPubkey)
        let sig = queryDict.string(forKey: QRCODE_GROUP_Sig)
        let version = queryDict.string(forKey: QRCODE_GROUP_Version)
        let config = PushGroupApplyConfiguration(
            groupId: groupId,
            groupName: name,
            avatarURL: avatarURL,
            createdAt: createdAt,
            sharePubkey: sharePubkey,
            sig: sig,
            version: version,
            completion: completion
        )
        ChatServiceInstance()?.pushGroupApply(config: config)
    }

    func handleChannelQRCode(
        queryDict: [String: String?],
        onSuccess: (() -> Void)?,
        onFailure: (() -> Void)?
    ) {
        guard let channelId = queryDict.string(forKey: QRCODE_CHANNEL_Id)?.trimmed,
              channelId.isEmpty == false
        else {
            onFailure?()
            return
        }

        ChatServiceInstance()?.pushChannelApplyOrMessage(
            channelId: channelId,
            onSuccess: onSuccess,
            onFailure: onFailure
        )
    }
}
