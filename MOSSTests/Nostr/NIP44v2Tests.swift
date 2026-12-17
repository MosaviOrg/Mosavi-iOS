//
//  NIP44v2Tests.swift
//  MOSS
//

import MossNostrKit
import XCTest

@testable import Mosavi

final class NIP44v2Tests: XCTestCase, NIP44v2Encrypting {
    private let sender = KeyPair.test
    private let receiver = KeyPair.test2

    func testEncryptDecryptRoundTrip() throws {
        let plaintext = "NIP44v2 round trip 测试 ✅"
        let payload = try encrypt(
            plaintext: plaintext,
            privateKeyA: sender.privateKeyHex,
            publicKeyB: receiver.publicKeyHex
        )
        let decrypted = try decrypt(
            payload: payload,
            privateKeyA: receiver.privateKeyHex,
            publicKeyB: sender.publicKeyHex
        )

        XCTAssertEqual(decrypted, plaintext)
    }

    func testEncryptDecryptBytesRoundTrip() throws {
        let plaintext = Data((0..<128).map(UInt8.init))
        let payload = try encryptWithBytes(
            plaintext: plaintext,
            privateKeyA: sender.privateKeyHex,
            publicKeyB: receiver.publicKeyHex
        )
        let decrypted = try decryptWithBytes(
            payload: payload,
            privateKeyA: receiver.privateKeyHex,
            publicKeyB: sender.publicKeyHex
        )

        XCTAssertEqual(decrypted, Array(plaintext))
    }

    func testDecryptTamperedPayloadThrowsMacInvalid() throws {
        let payload = try encrypt(
            plaintext: "tamper test",
            privateKeyA: sender.privateKeyHex,
            publicKeyB: receiver.publicKeyHex
        )
        var encryptedData = try XCTUnwrap(Data(base64Encoded: payload))
        let tamperIndex = 40
        XCTAssertTrue(encryptedData.count > tamperIndex, "payload data too short")
        encryptedData[tamperIndex] ^= 0x01
        let tamperedPayload = encryptedData.base64EncodedString()

        XCTAssertThrowsError(
            try decrypt(
                payload: tamperedPayload,
                privateKeyA: receiver.privateKeyHex,
                publicKeyB: sender.publicKeyHex
            )
        ) { error in
            guard case NIP44v2EncryptingError.macInvalid = error else {
                XCTFail("Expected macInvalid, got \(error)")
                return
            }
        }
    }

    func testDecryptInvalidPayloadThrowsUnknownVersion() {
        XCTAssertThrowsError(
            try decrypt(
                payload: "#invalid",
                privateKeyA: sender.privateKeyHex,
                publicKeyB: receiver.publicKeyHex
            )
        ) { error in
            guard case NIP44v2EncryptingError.unknownVersion(_) = error else {
                XCTFail("Expected unknownVersion, got \(error)")
                return
            }
        }
    }
}
