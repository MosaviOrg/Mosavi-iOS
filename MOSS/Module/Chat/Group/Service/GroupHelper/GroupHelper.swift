//
//  GroupHelper.swift
//  MOSS
//

import MossClientDB
import MossClientNet
import MossClientRelay
import Foundation
import MossNostrKit

class GroupHelper {

    static func getBotPubkey() -> String? {
        return BotPubkeyCache.shared.getPubkey()
    }

    /// Fetch group messages: when pulled into a group or joining on one's own, manually fetch the 20 most recent existing group messages
    static func getGroupMsgs(genPubkey: String) async throws {
        /* Fetch group messages */
        let limit = 20
        let fetch = GetGroupMessage()
        /// events sorted by createdAt in descending order
        let giftWrapEvents = try await fetch.getAsync(
            genPubkeys: [genPubkey],
            until: 0,
            limit: limit,
            from: .groupHelper
        )
        for event in giftWrapEvents.reversed() {
            RelayEventPublisher.shared.send(event, from: .groupHelper)
        }
    }

    /// Query the version numbers of all info of a group
    static func groupVersionNumber(for groupId: String) -> GroupVersionNumber {
        let metadataVer = GroupMetadataOpr.shared.findVer(id: groupId)
        let genkeyVer = GroupKeyOpr.shared.findVer(id: groupId)
        let memberVer = GroupMemberOpr.shared.findVer(id: groupId)

        return GroupVersionNumber(
            memberVer: memberVer,
            genkeyVer: genkeyVer,
            metadataVer: metadataVer
        )
    }

    /// Get the latest genkey
    static func getNewestGenkey(_ id: String) throws -> KeyPair {
        guard let genkeyEntity = GroupKeyOpr.shared.findGenkey(id: id),
            let genkey = KeyPair(privateKeyHex: genkeyEntity.privkey)
        else {
            throw GroupServiceError.keyNotFound
        }
        return genkey
    }

    /// Decrypt the genkey in the response data and generate GroupKeyEntity
    static func generateKeyEntity(
        groupId: String,
        keyPair: KeyPair,
        encryptedKey: String,
        encryptPubkey: String,
        genkeyVer: Int
    ) throws -> GroupKeyEntity {
        do {
            let genkey = try decryptGenkey(userKeyPair: keyPair, encryptedKey: encryptedKey, encryptPubkey: encryptPubkey)
            let entity = GroupKeyEntity(
                id: groupId,
                pubkey: genkey.publicKeyHex,
                privkey: genkey.privateKeyHex,
                ver: genkeyVer
            )
            return entity
        } catch {
            ChatELog("Decrypt genkey failed for groupId: \(groupId), encryptedKey: \(encryptedKey), encryptPubkey: \(encryptPubkey), genkeyVer: \(genkeyVer), error: \(error)")
            throw GroupServiceError.decryptGenkey
        }
    }

    /// When creating a group, build the group metadata parameters with fields encrypted by the gen key
    static func createGroupMetadataParams(
        name: String,
        avatarURL: URL? = nil,
        notice: String? = nil,
        requireReview: Bool,
        encryptWith encryptKey: KeyPair
    ) throws -> GroupChatApiMetadataParams {
        let _name = try GroupTool.encryptPlaintext(name, with: encryptKey)
        let _picture = try GroupTool.encryptPlaintext(avatarURL?.absoluteString, with: encryptKey)
        let _notice = try GroupTool.encryptPlaintext(notice, with: encryptKey)

        let metadata = GroupChatApiMetadataParams(
            name: _name,
            picture: avatarURL == nil ? nil : _picture,
            notice: notice == nil ? nil : _notice,
            requireReview: requireReview,
            metadataEncryptPubkey: encryptKey.publicKeyHex
        )
        return metadata
    }

    static func decryptGenkey(
        userKeyPair: KeyPair,
        encryptedKey: String,
        encryptPubkey: String
    ) throws -> KeyPair {
        struct Decrypter: NIP44v2Encrypting {}
        let decrypter = Decrypter()
        do {
            // Decrypt with the user's private key + the other party's public key
            let privateKey = try decrypter.decrypt(
                payload: encryptedKey,
                privateKeyA: userKeyPair.privateKeyHex,
                publicKeyB: encryptPubkey
            )
            guard let genkey = KeyPair(privateKeyHex: privateKey) else {
                throw GroupServiceError.invalidGenkey
            }
            return genkey
        } catch {
            ChatELog("Using self-key and encryptPubkey for decrypt genkey failed, error: \(error)")
        }

        do {
            // Decrypt with the client key + the other party's public key
            let clientKey = try AppTool.getClientKey()
            let privateKey = try decrypter.decrypt(
                payload: encryptedKey,
                privateKeyA: clientKey.privateKeyHex,
                publicKeyB: encryptPubkey
            )
            guard let genkey = KeyPair(privateKeyHex: privateKey) else {
                throw GroupServiceError.invalidGenkey
            }
            return genkey
        } catch {
            ChatELog("Using client-key and encryptPubkey for decrypt genkey failed, error: \(error)")
        }

        do {
            // Decrypt with the client key + own public key
            let clientKey = try AppTool.getClientKey()
            let privateKey = try decrypter.decrypt(
                payload: encryptedKey,
                privateKeyA: clientKey.privateKeyHex,
                publicKeyB: userKeyPair.publicKeyHex
            )
            guard let genkey = KeyPair(privateKeyHex: privateKey) else {
                throw GroupServiceError.invalidGenkey
            }
            return genkey
        } catch {
            ChatELog("Using client-key and self-pubkey for decrypt genkey failed, error: \(error)")
            throw error
        }
    }
}
