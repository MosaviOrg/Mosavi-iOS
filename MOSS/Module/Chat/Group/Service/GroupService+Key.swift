//
//  GroupService+Key.swift
//  MOSS
//

import MossNostrKit

extension GroupService: NIP44v2Encrypting {
    /// Generate encrypted genkeys for members
    /// - Parameters:
    ///   - encryptKey: key pair used to encrypt the genkey, the key pair of the current user (owner or admin)
    func generateMemberEncryptedGenkey(
        encryptKey: KeyPair,
        genkey: KeyPair,
        members pubkeys: [String]
    ) throws -> [GroupChatMemberEncryptedGenkey] {
        // Iterate over members and create the encrypted genkey
        let memberEncryptedGenkeyList = try pubkeys.map { pubkey in
            let encryptedKey = try encrypt(
                plaintext: genkey.privateKeyHex,
                privateKeyA: encryptKey.privateKeyHex,
                publicKeyB: pubkey
            )
            let memberEncryptedGenkey = GroupChatMemberEncryptedGenkey(
                pubkey: pubkey,
                encryptedKey: encryptedKey
            )
            return memberEncryptedGenkey
        }

        return memberEncryptedGenkeyList
    }

    /// If review is off, encrypt the genkey with the client pubkey as the shared key
    /// - Parameters:
    ///  - genkey: the newly generated genkey
    func generateClientEncryptedGenkey(genkey: KeyPair) throws -> String {
        let userKeyPair = keypair
        let clientKey = try AppTool.getClientKey()
        let encryptedKey = try encrypt(
            plaintext: genkey.privateKeyHex,
            privateKeyA: userKeyPair.privateKeyHex,
            publicKeyB: clientKey.publicKeyHex
        )

        return encryptedKey
    }
}
