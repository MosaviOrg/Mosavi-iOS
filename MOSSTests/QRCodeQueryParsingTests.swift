//
//  QRCodeQueryParsingTests.swift
//  MOSS
//

@testable import Mosavi
import XCTest

/// SEC-167: QR code query parsing must not trap on repeated parameter names.
final class QRCodeQueryParsingTests: XCTestCase {
    private func queryItems(_ string: String) -> [URLQueryItem] {
        URLComponents(string: "mosavi://group_apply?\(string)")?.queryItems ?? []
    }

    func testUniqueParametersAreKept() throws {
        let dict = try XCTUnwrap(QRCodeService.queryDictionary(from: queryItems("groupId=123&name=MyGroup")))
        XCTAssertEqual(dict.count, 2)
        XCTAssertEqual(dict["groupId"], .some("123"))
        XCTAssertEqual(dict["name"], .some("MyGroup"))
    }

    func testDuplicateParameterNameIsRejected() {
        XCTAssertNil(QRCodeService.queryDictionary(from: queryItems("groupId=123&groupId=456")))
        XCTAssertNil(QRCodeService.queryDictionary(from: queryItems("groupId=123&sig=a&name=x&sig=b")))
    }

    func testDuplicateWithSameValueIsRejected() {
        XCTAssertNil(QRCodeService.queryDictionary(from: queryItems("groupId=123&groupId=123")))
    }

    func testDuplicateAfterValuelessParameterIsRejected() {
        XCTAssertNil(QRCodeService.queryDictionary(from: queryItems("groupId&groupId=123")))
        XCTAssertNil(QRCodeService.queryDictionary(from: queryItems("groupId=123&groupId")))
        XCTAssertNil(QRCodeService.queryDictionary(from: queryItems("groupId&groupId")))
    }

    func testParameterNamesAreCaseSensitive() throws {
        let dict = try XCTUnwrap(QRCodeService.queryDictionary(from: queryItems("groupId=1&groupid=2")))
        XCTAssertEqual(dict["groupId"], .some("1"))
        XCTAssertEqual(dict["groupid"], .some("2"))
    }

    func testValuelessParameterIsKeptAsNil() throws {
        let dict = try XCTUnwrap(QRCodeService.queryDictionary(from: queryItems("groupId=123&name")))
        XCTAssertEqual(dict.count, 2)
        XCTAssertTrue(dict.keys.contains("name"))
        XCTAssertEqual(dict["name"], .some(nil))
    }

    func testEmptyValueIsKeptAsEmptyString() throws {
        let dict = try XCTUnwrap(QRCodeService.queryDictionary(from: queryItems("groupId=")))
        XCTAssertEqual(dict["groupId"], .some(""))
    }

    func testEmptyQueryItems() throws {
        let dict = try XCTUnwrap(QRCodeService.queryDictionary(from: []))
        XCTAssertTrue(dict.isEmpty)
    }
}
