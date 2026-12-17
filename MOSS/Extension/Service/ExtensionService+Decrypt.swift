//
//  ExtensionService+Decrypt.swift
//  MOSS
//

import Foundation
import MossNostrKit

extension ExtensionService: NIP44v2Encrypting {
    /// Decrypts DM content
    public func decryptedContent(_ content: String, pubkey: String) -> String? {
        guard let userPrivateKey else {
            ExtensionELog("Decrypt content error: userPrivateKey is nil")
            return nil
        }
        guard let userPubkey, !userPubkey.isEmpty else {
            ExtensionELog("Decrypt content error: userPubkey is nil")
            return nil
        }
        guard let keyPair = KeyPair(privateKeyHex: userPrivateKey),
              keyPair.publicKeyHex == userPubkey
        else {
            ExtensionELog("Decrypt content error: user keypair is inconsistent")
            return nil
        }
        do {
            let decryptedContentStr = try decrypt(payload: content, privateKeyA: userPrivateKey, publicKeyB: pubkey)
            return decryptedContentStr
        } catch {
            ExtensionELog("Decrypt content error: \(error)")
            return nil
        }
    }
    /// Decrypts group chat content
    public func decryptedContent(_ content: String, pubkey: String, genPubkey: String) -> String? {
        guard let userPrivateKey else {
            ExtensionELog("Decrypt group content error: userPrivateKey is nil")
            return nil
        }
        guard let userPubkey, !userPubkey.isEmpty else {
            ExtensionELog("Decrypt group content error: userPubkey is nil")
            return nil
        }
        guard let keyPair = KeyPair(privateKeyHex: userPrivateKey),
              keyPair.publicKeyHex == userPubkey
        else {
            ExtensionELog("Decrypt group content error: user keypair is inconsistent")
            return nil
        }
        guard let genkeyEntity = findGroupKey(pubkey: genPubkey) else {
            ExtensionELog("Decrypt group content error: group key not found for genPubkey \(genPubkey)")
            return nil
        }
        do {
            let decryptedContentStr = try decrypt(payload: content, privateKeyA: genkeyEntity.privkey, publicKeyB: pubkey)
            return decryptedContentStr
        } catch {
            ExtensionELog("Decrypt group content error: \(error)")
            return nil
        }
    }
}
