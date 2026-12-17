//
//  ExtensionDBHelper.swift
//  MOSS
//

import Foundation
import WCDBSwift

var extensionDBHelper: ExtensionDBHelper {
    ExtensionDBHelper.shared
}

var extensionDB: Database? {
    extensionDBHelper.database
}

class ExtensionDBHelper {
    private let models: [String: any TableCodable.Type] = [
        ExtensionSettingsEntity.tableName: ExtensionSettingsEntity.self,
        ExtensionGroupkey.tableName: ExtensionGroupkey.self,
        ExtensionUserEntity.tableName: ExtensionUserEntity.self
    ]

    public static let shared = ExtensionDBHelper()

    public private(set) var pubkey: String?
    public private(set) var database: Database?

    /// Opens the encrypted App Group database for `pubkey`.
    ///
    /// Fail-closed: if no key can be derived or the database cannot be opened encrypted,
    /// `database` stays `nil` and no plaintext database is created. Callers then treat the
    /// cached data (group keys, names) as missing, so notifications fall back to generic text.
    /// - Parameters:
    ///   - pubkey: The account public key.
    ///   - privateKey: The account private key (hex), read from the shared Keychain.
    ///   - recreateUnreadable: Whether an encrypted database the key cannot open may be deleted
    ///     and created again. Only the app passes `true`.
    /// - Returns: How the database was opened, or `nil` on failure.
    @discardableResult
    func initialize(
        pubkey: String,
        privateKey: String?,
        recreateUnreadable: Bool
    ) -> ExtensionDatabaseCipher.OpenOutcome? {
        clear()
        guard let containerURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: GROUP_NAME) else {
            ExtensionELog("ExtensionDBHelper Failed to get App Group container URL.")
            return nil
        }
        let dbPath = Self.databasePath(containerURL: containerURL, pubkey: pubkey)
        do {
            let (database, outcome) = try ExtensionDatabaseCipher.openDatabase(
                atPath: dbPath,
                privateKey: privateKey,
                pubkey: pubkey,
                recreateUnreadable: recreateUnreadable
            )
            self.pubkey = pubkey
            self.database = database
            ExtensionILog("ExtensionDBHelper initialize encrypted database, outcome: \(outcome)")
            createTables()
            return outcome
        } catch {
            ExtensionELog("ExtensionDBHelper initialize failed, database disabled: \(error)")
            return nil
        }
    }

    static func databasePath(containerURL: URL, pubkey: String) -> String {
        containerURL.path + "/wcdb/" + pubkey + "/database.db"
    }

    func clear() {
        pubkey = nil
        database = nil
    }

    private init() {}

    /// Table of push events that the main app used to import. That path was removed, so the
    /// table, which may still hold encrypted message events, is dropped on existing installs.
    private static let removedTableNames = ["ExtensionEvent"]

    private func createTables() {
        for tableName in Self.removedTableNames {
            do {
                try database?.drop(table: tableName)
            } catch {
                ExtensionELog("ExtensionDBHelper drop removed table error: \(error)")
            }
        }
        for (tableName, tableType) in models {
            guard let db = database else {
                return
            }
            do {
                try db.create(table: tableName, of: tableType)
            } catch {
                ExtensionELog("ExtensionDBHelper createTables error: \(error)")
            }
        }
    }
}
