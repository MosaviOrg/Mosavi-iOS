//
//  GroupTool.swift
//  MOSS
//

import Foundation
import MossKit
import MossNostrKit

class GroupTool {
    /// 64-character random string
    static func createSeed() -> String {
        return NostrUtils.getHexString(64)
    }
    /// sha256(pubkey, seed)
    /// Compute the group id
    static func getGroupId(owner pubkey: String, seed: String) -> String {
        let combinedString = pubkey + seed
        return SecureHash.sha256Hex(Data(combinedString.utf8))
    }
    /// sha256(pubkey, seed)
    /// Generate a new group id and seed
    static func createGroupIdAndSeed(owner pubkey: String) -> (id: String, seed: String) {
        let seed = createSeed()
        let id = GroupTool.getGroupId(owner: pubkey, seed: seed)
        return (id: id, seed: seed)
    }
    /// Create the key shared by members
    static func createGroupKey() -> KeyPair {
        return KeyPair()!  // Generate a key pair
    }
    /// Generate a hash from the roles JSON string and admin pubkeys, used to verify the roles_sig signature
    static func getRolesHash(rolesString: String, adminPubkey: String) -> String {
        let combinedString = rolesString + adminPubkey
        return SecureHash.sha256Hex(Data(combinedString.utf8))
    }
    /// Encrypt group metadata; returns an empty string if the input is empty
    static func encryptPlaintext(_ plaintext: String?, with encryptKey: KeyPair) throws -> String {
        guard let plaintext else {
            return ""
        }
        if plaintext.isEmpty {
            return ""
        }
        struct Eecrypter: NIP44v2Encrypting {}
        let encrypter = Eecrypter()
        let encryptedString = try encrypter.encrypt(
            plaintext: plaintext,
            privateKeyA: encryptKey.privateKeyHex,
            publicKeyB: encryptKey.publicKeyHex
        )
        return encryptedString
    }

    // Fixed enum values, stored separately by the client and the server
    enum SignaturePurpose {
        case groupOwnerPubkey(String)   // Signed by the owner pubkey

        var rawValue: String {
            switch self {
            case .groupOwnerPubkey:
                return "GROUP_OWNER_PUBKEY"
            }
        }
    }

    /// Build the Group message signature
    /// - Parameters:
    ///  - keyPair: key pair used for signing
    ///  - purpose: purpose of the signature, an enum value
    ///  - groupId: group id
    ///  - createdAt: signature timestamp, in ms
    static func buildSignatureMessage(
        keyPair: KeyPair,
        purpose: SignaturePurpose,
        groupId: String,
        createdAt: Int64
    ) throws -> String {
        func encode(_ value: String) -> String {
            return "\(value.count)\(value)"
        }
        var message = ""
        let prefix = encode(purpose.rawValue)
        message += prefix + "|"
        let groupIdEncoded = encode(groupId)
        message += groupIdEncoded
        switch purpose {
        case .groupOwnerPubkey(let newOwnerPubkey):
            let newOwnerEncoded = encode(newOwnerPubkey)
            message += newOwnerEncoded
        }
        let createdAtEncoded = encode(String(createdAt))
        message += createdAtEncoded

        let sha256String = message.sha256
        let sign = try keyPair.sign(sha256String)

        return sign
    }
}
