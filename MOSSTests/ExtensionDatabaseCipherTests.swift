//
//  ExtensionDatabaseCipherTests.swift
//  MOSSTests
//

import MossClientDB
import MossNostrKit
import WCDBSwift
import XCTest
@testable import Mosavi

final class ExtensionDatabaseCipherTests: XCTestCase {
    private var directory: URL!
    private var databasePath: String!

    private var account: KeyPair { .test }
    private var otherAccount: KeyPair { .test2 }

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("ExtensionDatabaseCipherTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        databasePath = directory.appendingPathComponent("database.db").path
    }

    override func tearDownWithError() throws {
        Database(at: databasePath).close()
        try? FileManager.default.removeItem(at: directory)
    }

    // MARK: - Key derivation

    func testDerivedKeyIsStable() throws {
        let first = try ExtensionDatabaseCipher.deriveKey(privateKey: account.privateKeyHex, pubkey: account.publicKeyHex)
        let second = try ExtensionDatabaseCipher.deriveKey(privateKey: account.privateKeyHex, pubkey: account.publicKeyHex)
        XCTAssertEqual(first, second)
        XCTAssertEqual(first.count, 32)

        // Hex case does not change the key.
        let upper = try ExtensionDatabaseCipher.deriveKey(
            privateKey: account.privateKeyHex.uppercased(),
            pubkey: account.publicKeyHex.uppercased()
        )
        XCTAssertEqual(first, upper)
    }

    func testDerivedKeyMatchesKnownValue() throws {
        // Pins the derivation (label, salt, info), so an accidental change cannot silently
        // make every existing extension database unreadable.
        let key = try ExtensionDatabaseCipher.deriveKey(
            privateKey: otherAccount.privateKeyHex,
            pubkey: KeyPair.test2Pubkey
        )
        XCTAssertEqual(key.map { String(format: "%02x", $0) }.joined(), Self.expectedTest2KeyHex)
    }

    func testDerivedKeyDiffersFromAccountDatabaseKey() throws {
        let extensionKey = try ExtensionDatabaseCipher.deriveKey(
            privateKey: account.privateKeyHex,
            pubkey: account.publicKeyHex
        )
        let accountKey = try AccountDatabaseCipher.deriveKey(
            privateKey: account.privateKeyHex,
            pubkey: account.publicKeyHex
        )
        XCTAssertNotEqual(extensionKey, accountKey)
        XCTAssertNotEqual(ExtensionDatabaseCipher.keyDerivationLabel, "moss-db-v1")
    }

    func testDerivedKeyIsBoundToAccount() throws {
        let key = try ExtensionDatabaseCipher.deriveKey(privateKey: account.privateKeyHex, pubkey: account.publicKeyHex)
        let otherKey = try ExtensionDatabaseCipher.deriveKey(
            privateKey: otherAccount.privateKeyHex,
            pubkey: otherAccount.publicKeyHex
        )
        let otherPubkey = try ExtensionDatabaseCipher.deriveKey(
            privateKey: account.privateKeyHex,
            pubkey: otherAccount.publicKeyHex
        )
        XCTAssertNotEqual(key, otherKey)
        XCTAssertNotEqual(key, otherPubkey)
    }

    func testMissingOrInvalidPrivateKeyThrows() {
        XCTAssertThrowsError(try ExtensionDatabaseCipher.deriveKey(privateKey: nil, pubkey: account.publicKeyHex)) {
            XCTAssertEqual($0 as? ExtensionDatabaseCipher.CipherError, .missingPrivateKey)
        }
        XCTAssertThrowsError(try ExtensionDatabaseCipher.deriveKey(privateKey: "", pubkey: account.publicKeyHex)) {
            XCTAssertEqual($0 as? ExtensionDatabaseCipher.CipherError, .missingPrivateKey)
        }
        XCTAssertThrowsError(try ExtensionDatabaseCipher.deriveKey(privateKey: "xyz", pubkey: account.publicKeyHex)) {
            XCTAssertEqual($0 as? ExtensionDatabaseCipher.CipherError, .invalidPrivateKey)
        }
    }

    // MARK: - Opening

    func testWithoutKeyNoDatabaseIsCreated() {
        for privateKey in [nil, "", "not-hex"] as [String?] {
            XCTAssertThrowsError(try open(privateKey: privateKey, recreateUnreadable: true))
            XCTAssertFalse(FileManager.default.fileExists(atPath: databasePath))
            XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: directory.path), [])
        }
    }

    func testNewDatabaseIsEncrypted() throws {
        let (database, outcome) = try open(privateKey: account.privateKeyHex, recreateUnreadable: false)
        XCTAssertEqual(outcome, .created)
        try database.create(table: ExtensionGroupkey.tableName, of: ExtensionGroupkey.self)
        try database.insert(Self.groupKey, intoTable: ExtensionGroupkey.tableName)
        database.close()

        XCTAssertTrue(FileManager.default.fileExists(atPath: databasePath))
        XCTAssertFalse(ExtensionDatabaseCipher.hasPlaintextHeader(atPath: databasePath))
        let fileData = try Data(contentsOf: URL(fileURLWithPath: databasePath))
        XCTAssertNil(fileData.range(of: Data(Self.groupKey.privkey.utf8)), "group private key must not be stored in plaintext")

        // The same key opens it again and reads the data.
        let (reopened, reopenOutcome) = try open(privateKey: account.privateKeyHex, recreateUnreadable: false)
        XCTAssertEqual(reopenOutcome, .opened)
        let stored: ExtensionGroupkey? = try reopened.getObject(fromTable: ExtensionGroupkey.tableName)
        XCTAssertEqual(stored?.privkey, Self.groupKey.privkey)
        reopened.close()

        // Without a key it cannot be read as plaintext. WCDB keeps the cipher configuration per
        // path within a process, so read a copy at a fresh path.
        let plain = Database(at: try copyOfDatabase())
        XCTAssertThrowsError(try plain.getValue(
            from: StatementSelect().select(Column.all().count()).from("sqlite_master")
        ))
        plain.close()
    }

    func testDatabaseIsNotEncryptedWithAccountDatabaseKey() throws {
        let (database, _) = try open(privateKey: account.privateKeyHex, recreateUnreadable: false)
        database.close()

        let accountKey = try AccountDatabaseCipher.deriveKey(
            privateKey: account.privateKeyHex,
            pubkey: account.publicKeyHex
        )
        let other = Database(at: try copyOfDatabase())
        other.setCipher(key: accountKey)
        XCTAssertThrowsError(try other.getValue(
            from: StatementSelect().select(Column.all().count()).from("sqlite_master")
        ))
        other.close()
    }

    func testExtensionDoesNotDeleteUnreadableDatabase() throws {
        let (database, _) = try open(privateKey: account.privateKeyHex, recreateUnreadable: false)
        database.close()
        let before = try Data(contentsOf: URL(fileURLWithPath: databasePath))

        XCTAssertThrowsError(try open(privateKey: otherAccount.privateKeyHex, recreateUnreadable: false)) {
            XCTAssertEqual($0 as? ExtensionDatabaseCipher.CipherError, .cannotOpen)
        }
        XCTAssertEqual(try Data(contentsOf: URL(fileURLWithPath: databasePath)), before)
    }

    func testAppRecreatesUnreadableDatabase() throws {
        let (database, _) = try open(privateKey: account.privateKeyHex, recreateUnreadable: false)
        database.close()

        let (recreated, outcome) = try open(privateKey: otherAccount.privateKeyHex, recreateUnreadable: true)
        XCTAssertEqual(outcome, .recreated)
        recreated.close()
        XCTAssertFalse(ExtensionDatabaseCipher.hasPlaintextHeader(atPath: databasePath))
    }

    func testPlaintextDatabaseFromEarlierVersionIsReplaced() throws {
        // A database as earlier versions wrote it: no cipher, group private key in plaintext.
        let legacy = Database(at: databasePath)
        try legacy.create(table: ExtensionGroupkey.tableName, of: ExtensionGroupkey.self)
        try legacy.insert(Self.groupKey, intoTable: ExtensionGroupkey.tableName)
        legacy.close()
        XCTAssertTrue(ExtensionDatabaseCipher.hasPlaintextHeader(atPath: databasePath))

        // The notification service extension also replaces it.
        let (database, outcome) = try open(privateKey: account.privateKeyHex, recreateUnreadable: false)
        XCTAssertEqual(outcome, .recreated)
        XCTAssertFalse(try database.isTableExists(ExtensionGroupkey.tableName))
        database.close()

        XCTAssertFalse(ExtensionDatabaseCipher.hasPlaintextHeader(atPath: databasePath))
        for file in try FileManager.default.contentsOfDirectory(atPath: directory.path) {
            let data = try Data(contentsOf: directory.appendingPathComponent(file))
            XCTAssertNil(data.range(of: Data(Self.groupKey.privkey.utf8)), "\(file) still holds the plaintext key")
        }
    }

    // MARK: - Helpers

    /// Copies the closed database file to a new path in the test directory.
    private func copyOfDatabase() throws -> String {
        let copy = directory.appendingPathComponent("copy-\(UUID().uuidString).db")
        try FileManager.default.copyItem(at: URL(fileURLWithPath: databasePath), to: copy)
        return copy.path
    }

    private func open(
        privateKey: String?,
        recreateUnreadable: Bool
    ) throws -> (database: Database, outcome: ExtensionDatabaseCipher.OpenOutcome) {
        try ExtensionDatabaseCipher.openDatabase(
            atPath: databasePath,
            privateKey: privateKey,
            pubkey: account.publicKeyHex,
            recreateUnreadable: recreateUnreadable
        )
    }

    private static let groupKey = ExtensionGroupkey(
        id: "group-id",
        pubkey: "4f355bdcb7cc0af728ef3cceb9615d90684bb5b2ca5f859ab0f0b704075871aa",
        privkey: "5c0c523f52a5b6fad39ed2403092df8cebc36318b39383bca6c00808626fab3a",
        ver: 1,
        insertedAt: 1
    )

    private static let expectedTest2KeyHex = "626b6ef28923b96de826cfd39216b18d8ec97ca45d691ab375b51ed5ae0f0e49"
}
