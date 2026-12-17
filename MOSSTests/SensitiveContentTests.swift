//
//  SensitiveContentTests.swift
//  MOSS
//

import MossClientDB
import MossNostrKit
import XCTest

@testable import Mosavi

final class SensitiveContentTests: XCTestCase {

    // MARK: - Should return false (contains sensitive content)

    func testBasicVariants() throws {
        // Basic variants
        XCTAssertFalse(verifySensitiveContent("mosavi"))
        XCTAssertFalse(verifySensitiveContent("MOSAVI"))
        XCTAssertFalse(verifySensitiveContent("MoSaVi"))
        XCTAssertFalse(verifySensitiveContent("Mosavi"))
        XCTAssertFalse(verifySensitiveContent("ｍｏｓａｖｉ"))  // fullwidth characters
    }

    func testLeetSpeakVariants() throws {
        // Leet speak variants
        XCTAssertFalse(verifySensitiveContent("m0sav1"))
        XCTAssertFalse(verifySensitiveContent("M0$4V!"))
        XCTAssertFalse(verifySensitiveContent("m0s4vi"))
        XCTAssertFalse(verifySensitiveContent("mo$avi"))
        XCTAssertFalse(verifySensitiveContent("mos@v1"))
    }

    func testWithSeparators() throws {
        // With separators
        XCTAssertFalse(verifySensitiveContent("m.o.s.a.v.i"))
        XCTAssertFalse(verifySensitiveContent("m_o_s_a_v_i"))
        XCTAssertFalse(verifySensitiveContent("m-o-s-a-v-i"))
        XCTAssertFalse(verifySensitiveContent("m o s a v i"))
    }

    func testUnicodeHomoglyphs() throws {
        // Unicode homoglyphs (Cyrillic letters, etc.)
        XCTAssertFalse(verifySensitiveContent("мosavi"))  // м = Cyrillic letter
        XCTAssertFalse(verifySensitiveContent("моsаvі"))  // mixed Cyrillic letters
        XCTAssertFalse(verifySensitiveContent("μοsαvι"))  // Greek letters
    }

    func testMixedScenarios() throws {
        // Mixed scenarios
        XCTAssertFalse(verifySensitiveContent("User_M0SAVI_123"))
        XCTAssertFalse(verifySensitiveContent("hello mosavi world"))
        XCTAssertFalse(verifySensitiveContent("my name is mosavi"))
        XCTAssertFalse(verifySensitiveContent("m.0.s.4.v.1"))
    }

    // MARK: - Should return true (no sensitive content)

    func testNormalStrings() throws {
        // Normal strings
        XCTAssertTrue(verifySensitiveContent("hello"))
        XCTAssertTrue(verifySensitiveContent("正常用户名"))
        XCTAssertTrue(verifySensitiveContent("random123"))
        XCTAssertTrue(verifySensitiveContent("测试昵称"))
        XCTAssertTrue(verifySensitiveContent("user_name_test"))
    }

    func testIncompleteMatches() throws {
        // Incomplete matches
        XCTAssertTrue(verifySensitiveContent("moss"))  // only moss, not the full mosavi
        XCTAssertTrue(verifySensitiveContent("mosa"))  // incomplete
        XCTAssertTrue(verifySensitiveContent("savi"))  // incomplete
        XCTAssertTrue(verifySensitiveContent("avi"))  // incomplete
    }

    func testEmptyAndWhitespace() throws {
        // Empty string and whitespace
        XCTAssertTrue(verifySensitiveContent(""))
        XCTAssertTrue(verifySensitiveContent(" "))
        XCTAssertTrue(verifySensitiveContent("   "))
    }

    func testSpecialCharactersOnly() throws {
        // Special characters only
        XCTAssertTrue(verifySensitiveContent("!@#$%^&*()"))
        XCTAssertTrue(verifySensitiveContent("._-"))
        XCTAssertTrue(verifySensitiveContent("123456"))
    }

    func testZeroWidthCharacters() throws {
        // Zero-width characters
        XCTAssertFalse(verifySensitiveContent("m\u{200B}osavi"))  // zero-width space inserted in the middle of the sensitive word
        XCTAssertFalse(verifySensitiveContent("m\u{200C}osavi"))  // zero-width non-joiner inserted in the middle of the sensitive word
        XCTAssertFalse(verifySensitiveContent("m\u{200D}osavi"))  // zero-width joiner inserted in the middle of the sensitive word
        XCTAssertFalse(verifySensitiveContent("mo⁠savi"))  // zero-width no-break space inserted in the middle of the sensitive word
        XCTAssertFalse(verifySensitiveContent("m​o​s​a​v​i"))  // zero-width no-break space inserted in the middle of the sensitive word
    }

    func testGroupKeyDescriptionDoesNotExposePrivateKey() {
        let privateKey = String(repeating: "b", count: 64)
        let entity = GroupKeyEntity(
            id: "group-id",
            pubkey: String(repeating: "c", count: 64),
            privkey: privateKey,
            ver: 1
        )

        XCTAssertFalse(entity.description.contains(privateKey))
        XCTAssertFalse(entity.description.contains("privkey:"))
    }

    func testMessageDescriptionDoesNotExposePlaintext() {
        let plaintext = "private message content"
        let entity = MessageEntity(
            id: "message-id",
            pubkey: String(repeating: "d", count: 64),
            kind: .directMessage,
            content: plaintext,
            createdAt: 1,
            plaintext: plaintext,
            chatId: String(repeating: "e", count: 64),
            type: MessageType.text.rawValue
        )

        XCTAssertFalse(entity.description.contains(plaintext))
        XCTAssertFalse(entity.description.contains("plaintext:"))
    }

    func testKeyPairDescriptionDoesNotExposePrivateKey() {
        let keyPair = KeyPair.test

        XCTAssertFalse(keyPair.description.contains(keyPair.privateKeyHex))
        XCTAssertFalse(keyPair.description.contains(keyPair.nsec))
        XCTAssertTrue(keyPair.description.contains(keyPair.publicKeyHex))
    }
}
