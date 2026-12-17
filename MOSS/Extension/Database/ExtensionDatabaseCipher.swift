//
//  ExtensionDatabaseCipher.swift
//  MOSS
//

import CryptoKit
import Foundation
import WCDBSwift

/// Encryption for the App Group database shared by the app and the notification service extension.
///
/// The database caches group private keys, so it is always opened with SQLCipher and never
/// falls back to plaintext. The key is derived from the account private key, which both
/// processes already read from the shared Keychain (see ``ExtensionSecureStore``); the key
/// itself is never stored.
enum ExtensionDatabaseCipher {
    /// Domain separation label for the extension database key. It differs from the label the
    /// account database uses in MossClientDB (`moss-db-v1`), so the two databases never share a key.
    /// Changing it makes existing extension databases unreadable (they are then rebuilt).
    static let keyDerivationLabel = "moss-extension-db-v1"

    /// Length of the derived key, in bytes.
    static let derivedKeyByteCount = 32

    enum CipherError: LocalizedError, Equatable {
        /// No account private key is available, so no key can be derived.
        case missingPrivateKey
        /// The private key is not valid hex.
        case invalidPrivateKey
        /// The linked SQLite library is not SQLCipher.
        case cipherUnavailable
        /// The derived key cannot open the existing database.
        case cannotOpen
        /// The database file is still plaintext after opening.
        case databaseNotEncrypted

        var errorDescription: String? {
            switch self {
            case .missingPrivateKey:
                return "Account private key is not available"
            case .invalidPrivateKey:
                return "Account private key is not valid hex"
            case .cipherUnavailable:
                return "SQLCipher is unavailable"
            case .cannotOpen:
                return "Extension database cannot be opened with the derived key"
            case .databaseNotEncrypted:
                return "Extension database file is not encrypted"
            }
        }
    }

    /// How ``openDatabase(atPath:privateKey:pubkey:recreateUnreadable:)`` got its database.
    enum OpenOutcome: Equatable {
        /// An existing encrypted database was opened.
        case opened
        /// No database existed, so a new encrypted one was created.
        case created
        /// A plaintext database from an earlier version, or one the key could not open, was
        /// deleted and a new encrypted one was created.
        case recreated
    }

    /// Derives the extension database key with HKDF-SHA256.
    ///
    /// - Parameters:
    ///   - privateKey: The account private key as a hex string (either case).
    ///   - pubkey: The account public key, binding the key to this account.
    /// - Returns: A 32-byte key.
    static func deriveKey(privateKey: String?, pubkey: String) throws -> Data {
        guard let privateKey, !privateKey.isEmpty else {
            throw CipherError.missingPrivateKey
        }
        guard let keyMaterial = Data(extensionKeyHex: privateKey), !keyMaterial.isEmpty else {
            throw CipherError.invalidPrivateKey
        }
        let derived = HKDF<SHA256>.deriveKey(
            inputKeyMaterial: SymmetricKey(data: keyMaterial),
            salt: Data(keyDerivationLabel.utf8),
            info: Data("\(keyDerivationLabel)|\(pubkey.lowercased())".utf8),
            outputByteCount: derivedKeyByteCount
        )
        return derived.withUnsafeBytes { Data($0) }
    }

    /// Opens the encrypted extension database at `path`. Never opens or creates a plaintext database.
    ///
    /// - A plaintext file from an earlier version is deleted first. It only caches data the app
    ///   copies from its own database (group keys, user names, badge count), so the app rebuilds it.
    /// - With `recreateUnreadable`, an encrypted file the key cannot open is deleted and created
    ///   again. The app passes `true`; the notification service extension passes `false`, so it
    ///   never deletes a database the app may be using and just fails.
    /// - If no key can be derived, nothing is created and the call throws.
    ///
    /// - Throws: ``CipherError``
    static func openDatabase(
        atPath path: String,
        privateKey: String?,
        pubkey: String,
        recreateUnreadable: Bool
    ) throws -> (database: Database, outcome: OpenOutcome) {
        // Derive first: without a key nothing may touch the file system.
        let key = try deriveKey(privateKey: privateKey, pubkey: pubkey)

        var recreated = false
        if hasPlaintextHeader(atPath: path) {
            ExtensionILog("ExtensionDatabaseCipher removing plaintext database from an earlier version")
            try removeDatabaseFiles(atPath: path)
            recreated = true
        }

        let existed = fileExists(atPath: path)
        do {
            let database = try openVerified(atPath: path, key: key)
            let outcome: OpenOutcome = recreated ? .recreated : (existed ? .opened : .created)
            return (database, outcome)
        } catch CipherError.cannotOpen where recreateUnreadable && existed {
            ExtensionELog("ExtensionDatabaseCipher cannot open existing database, recreating it")
            try removeDatabaseFiles(atPath: path)
            let database = try openVerified(atPath: path, key: key)
            return (database, .recreated)
        }
    }

    // MARK: - Private

    private static func openVerified(atPath path: String, key: Data) throws -> Database {
        let existed = fileExists(atPath: path)
        let database = Database(at: path)
        do {
            database.setCipher(key: key)
            // WCDB reads the first page while opening a handle, so with a wrong key even
            // `PRAGMA cipher_version` fails. A failed query means `cannotOpen`; only an
            // empty result means SQLCipher is not linked.
            let cipherVersion: String
            do {
                cipherVersion = try database.getValue(
                    from: StatementPragma().pragma(.cipherVersion)
                )?.stringValue ?? ""
            } catch {
                throw CipherError.cannotOpen
            }
            guard !cipherVersion.isEmpty else {
                throw CipherError.cipherUnavailable
            }
            do {
                // Read the schema to confirm the key actually decrypts the pages.
                _ = try database.getValue(
                    from: StatementSelect().select(Column.all().count()).from("sqlite_master")
                )
            } catch {
                throw CipherError.cannotOpen
            }
            guard !hasPlaintextHeader(atPath: path) else {
                throw CipherError.databaseNotEncrypted
            }
            return database
        } catch {
            database.close()
            if !existed {
                // Do not leave behind a file this call created.
                try? database.removeFiles()
            }
            ExtensionELog("ExtensionDatabaseCipher open failed: \(error)")
            throw error
        }
    }

    private static func removeDatabaseFiles(atPath path: String) throws {
        let database = Database(at: path)
        database.close()
        try database.removeFiles()
    }

    private static func fileExists(atPath path: String) -> Bool {
        FileManager.default.fileExists(atPath: path)
    }

    /// Returns whether the file starts with the plaintext SQLite header (`SQLite format 3\0`).
    /// Returns `false` for a missing or empty file.
    static func hasPlaintextHeader(atPath path: String) -> Bool {
        guard let handle = FileHandle(forReadingAtPath: path) else {
            return false
        }
        defer { try? handle.close() }
        let header = handle.readData(ofLength: plaintextHeader.count)
        return header == plaintextHeader
    }

    private static let plaintextHeader = Data("SQLite format 3\u{0}".utf8)
}

private extension Data {
    /// Decodes a hex string. Returns `nil` for odd lengths or non-hex characters.
    init?(extensionKeyHex hexString: String) {
        let characters = Array(hexString.utf8)
        guard characters.count.isMultiple(of: 2) else { return nil }
        var bytes = [UInt8]()
        bytes.reserveCapacity(characters.count / 2)
        var index = 0
        while index < characters.count {
            guard let high = Self.nibble(characters[index]),
                  let low = Self.nibble(characters[index + 1]) else {
                return nil
            }
            bytes.append(high << 4 | low)
            index += 2
        }
        self.init(bytes)
    }

    static func nibble(_ character: UInt8) -> UInt8? {
        switch character {
        case UInt8(ascii: "0")...UInt8(ascii: "9"):
            return character - UInt8(ascii: "0")
        case UInt8(ascii: "a")...UInt8(ascii: "f"):
            return character - UInt8(ascii: "a") + 10
        case UInt8(ascii: "A")...UInt8(ascii: "F"):
            return character - UInt8(ascii: "A") + 10
        default:
            return nil
        }
    }
}
