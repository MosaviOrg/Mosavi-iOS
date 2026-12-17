//
//  GroupChatDBCoordinator+Metadata.swift
//  MOSS
//

import MossClientDB
import MossNostrKit

extension GroupChatDBCoordinator {

    /// Key (first element) after decrypting encryptedMetadata in GroupChatMetadata
    enum DecryptedMetadataKeys: String {
        case name
        case avatarURL = "picture"
        case notice
    }

    /// Decrypted group metadata
    struct DecryptedMetadata {
        var name: String?
        var avatarURL: URL?
        var notice: String?

        var isEmpty: Bool {
            return name == nil && avatarURL == nil && notice == nil
        }

        mutating func set(key: DecryptedMetadataKeys, value: String) {
            switch key {
            case .name:
                self.name = value
            case .avatarURL:
                self.avatarURL = URL(string: value)
            case .notice:
                self.notice = value
            }
        }
    }

    /// Process all metadata, decrypting with the genkey inside; the genkey must be updated to the latest before calling
    /// - Parameters:
    ///   - groupId: group ID
    ///   - versionNumber: version number
    ///   - owner: owner public key (optional); if omitted, the currently stored owner is used
    ///   - metadata: group metadata response body
    /// - Returns: the updated group metadata entity
    @discardableResult
    func handleMetadataUpdated(
        groupId: String,
        versionNumber: GroupVersionNumber,
        owner: String? = nil,
        metadata: GroupChatMetadata
    ) throws -> GroupMetadataEntity {
        /* metadata */
        let metadataCommonDTO = Self.generateMetadataCommonDTO(
            groupId: groupId,
            userKeyPair: userKeyPair,
            metadata: metadata,
            versionNumber: versionNumber
        )
        let entity = try groupMetadataOpr.upsert(with: metadataCommonDTO)
        // Update the chat table
        try? ChatOpr.shared.upsert(id: groupId, type: .group, createdAt: metadata.createdAt)
        // Handle the burn after reading setting
        if let ttlContent = metadata.burnAfterRead {
            let chatMetadataEntity = ChatMetadataEntity(id: groupId, barType: ttlContent.type, barTTL: ttlContent.ttl)
            try ChatMetadataOpr.shared.upsertForBARTTL(chatMetadataEntity)
        }
        // Update the extension chat data
        extensionService.updateExtensionChat(key: groupId, name: metadataCommonDTO.name)
        if entity.disbanded == true {
            // If the group has been dissolved, delete the member data
            try groupMemberOpr.deleteAll(id: groupId)
        }

        return entity
    }

    func updateChattingState(groupId: String, chatting: Bool) throws {
        try? ChatOpr.shared.upsert(id: groupId, type: .group, chatting: chatting)
    }

    /// Generate the group metadata DTO (fields shared by all members)
    static func generateMetadataCommonDTO(
        groupId: String,
        userKeyPair: KeyPair,
        metadata: GroupChatMetadata,
        versionNumber: GroupVersionNumber
    ) -> GroupMetadataCommonDTO {
        // Use an empty object if decryption fails
        var decryptedMetadata = DecryptedMetadata()
        do {
            decryptedMetadata = try decryptMetadataValue(
                data: metadata.encryptedMetadata,
                using: metadata.metadataEncryptPubkey
            )
        } catch {
            logError("Error decrypting metadata: \(error)")
        }

        let dto = GroupMetadataCommonDTO(
            id: groupId,
            name: decryptedMetadata.name,
            avatarURL: decryptedMetadata.avatarURL,
            notice: decryptedMetadata.notice,
            disbanded: metadata.disbanded,
            requireReview: metadata.requireReview,
            createdAt: metadata.createdAt,
            encryptedMetadata: metadata.encryptedMetadata,
            encryptPubkey: metadata.metadataEncryptPubkey,
            version: metadata.version ?? "0.0.0",
            // If decryption fails, use version 0 so later metadata updates can overwrite the old data
            ver: decryptedMetadata.isEmpty ? 0 : versionNumber.metadataVer
        )
        return dto
    }

    /// Decrypt a group metadata value
    /// If the genkey is not found or decryption fails, an error is logged and an empty DecryptedMetadata object is returned
    static func decryptMetadataValue(data: [[String]], using encryptPubkey: String) throws -> DecryptedMetadata {
        guard let keyEntity = GroupKeyOpr.shared.find(pubkey: encryptPubkey),
            let keyPair = KeyPair(privateKeyHex: keyEntity.privkey)
        else {
            throw GroupServiceError.keyNotFound
        }

        struct Decrypter: NIP44v2Encrypting {}
        let decrypter = Decrypter()

        var decryptedMetadata = DecryptedMetadata()

        try data.forEach { pair in
            guard pair.count >= 2 else {
                logError("Invalid encrypted metadata pair: \(pair)")
                return
            }

            guard let key = DecryptedMetadataKeys(rawValue: pair[0]) else {
                // Unknown key, skip
                return
            }

            let encryptedValue = pair[1]
            if encryptedValue.isEmpty {
                // An empty value is a valid update, e.g. clearing the group notice.
                decryptedMetadata.set(key: key, value: "")
                return
            }

            let decrypted: String
            do {
                decrypted = try decrypter.decrypt(payload: encryptedValue, privateKeyA: keyPair.privateKeyHex, publicKeyB: encryptPubkey)
            } catch {
                logError("Failed to decrypt metadata value for key: \(pair[0]) with pubkey: \(encryptPubkey)")
                throw error
            }

            decryptedMetadata.set(key: key, value: decrypted)
        }
        return decryptedMetadata
    }
}
