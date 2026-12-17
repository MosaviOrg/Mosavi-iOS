//
//  VersionService+MigrateMessage.swift
//  MOSS
//

import MossClientDB
import MossClientRelay
import MossNostrKit

extension SettingsEntityName {
    /// Timestamp of the message migration at the last upgrade
    static var lastMigrateMessageTime = registerName("lastMigrateMessageTime")
}

extension VersionService {
    /// On every version update, query the message table for messages with incompatible == true and reprocess them
    internal func migrateIncompatibleMessages(keyPair: KeyPair) {
        DispatchQueue.global(qos: .utility).async {
            // Record the creation time of the earliest incompatible message as the starting point of the next migration
            // The current time is not used, to avoid missing historical messages received after the migration
            var lastDealTime: Int64 = 0
            // Query all incompatible messages since the last migration
            let lastMigrateTime: Int64? = SettingsOpr.shared.findByName(name: .lastMigrateMessageTime)
            let incompatibleMessages = MessageOpr.shared.findIncompatibleMessages(since: lastMigrateTime)
            // Reparse incompatible messages
            let messages = self.reprocessIncompatibleMessages(incompatibleMessages, keyPair: keyPair)
            let entities = self.convertToEntity(messages)

            // Only take messages the current version is compatible with; the rest stay in the database for the next migration
            let result = entities.filter {
                // Record the creation time of the earliest message as the starting point of the next migration
                lastDealTime = lastDealTime > 0 ? min(lastDealTime, $0.createdAt) : $0.createdAt
                if $0.incompatible == true {
                    return false
                }
                return true
            }

            try? UserDatabaseHelper.run(transaction: { _ in
                for entity in result {
                    // Insert (overwrite) the compatible messages
                    try? MessageOpr.shared.replace(with: entity)
                }
            })

            if lastDealTime > 0 {
                // Update the last migration time
                try? SettingsOpr.shared.upsert(name: .lastMigrateMessageTime, value: lastDealTime)
            }
        }
    }

    /// Reparse incompatible messages
    private func reprocessIncompatibleMessages(_ entities: [MessageEntity], keyPair: KeyPair) -> [MessageEventHandler.ProcessMessage] {
        if entities.isEmpty {
            return []
        }
        let msgEventHandler = MessageEventHandler(keyPair: keyPair)
        let result: [MessageEventHandler.ProcessMessage] = entities.compactMap({ entity in
            let event = NostrEvent(
                id: entity.id,
                // Prefer originalPubkey when rebuilding the event
                pubkey: entity.extra?.originalPubkey ?? entity.pubkey,
                createdAt: entity.createdAt,
                kind: entity.kind,
                tags: entity.tags,
                content: entity.content,
                signature: nil
            ).convertToSubEvent()
            guard let msgEvent = event as? MessageEvent else {
                return nil
            }
            do {
                let data = try msgEventHandler.processMessageEvent(event: msgEvent, extra: entity.extra, from: .versionUpgrade)
                return data
            } catch {
                APPELog("VersionService migrateIncompatibleMessages, failed to reprocess incompatible message id: \(entity.id), error: \(error)")
                return nil
            }
        })
        return result
    }

    private func convertToEntity(_ messages: [MessageEventHandler.ProcessMessage]) -> [MessageEntity] {
        let messageOpr = MessageOpr.shared
        let entities = messages.compactMap { el in
            do {
                let entity = try messageOpr.generateEntity(from: el.event, plaintext: el.plaintext, extra: el.extra)
                return entity
            } catch {
                APPELog("VersionService convertMessages, failed to generate entity from message event id: \(el.event.id), error: \(error)")
                // Delete messages that fail to process
                messageOpr.delete(id: el.event.id)
                return nil
            }
        }
        return entities
    }
}
