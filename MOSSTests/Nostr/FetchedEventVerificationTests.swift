//
//  FetchedEventVerificationTests.swift
//  MOSSTests
//

import Foundation
import MossNostrKit
import XCTest

@testable import Mosavi

/// Events in chat API responses come over HTTP, not from a relay, so the responses must drop
/// events whose id or signature does not verify (#2637).
final class FetchedEventVerificationTests: XCTestCase {
    private struct EventFactory: EventCreate {}

    private let channelId = String(repeating: "c", count: 64)

    private func signedEvent(_ content: String) throws -> NostrEvent {
        try EventFactory().CreateChannelMessage(
            channelId: channelId,
            content: content,
            signedBy: KeyPair.test
        )
    }

    private func json(_ event: NostrEvent) throws -> [String: Any] {
        let data = try JSONEncoder().encode(event)
        return try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
    }

    private func tampered(_ event: NostrEvent, field: String, value: String) throws -> [String: Any] {
        var object = try json(event)
        XCTAssertNotNil(object[field], "unexpected JSON field \(field)")
        object[field] = value
        return object
    }

    private func flipLastHexDigit(_ hex: String) -> String {
        String(hex.dropLast()) + (hex.last == "0" ? "1" : "0")
    }

    private func decode<T: Decodable>(_ type: T.Type, _ object: [String: Any]) throws -> T {
        let data = try JSONSerialization.data(withJSONObject: object)
        return try JSONDecoder().decode(type, from: data)
    }

    /// A valid event followed by copies forged by changing the id, the signature and the content.
    private func validAndForgedEvents() throws -> (valid: NostrEvent, events: [[String: Any]]) {
        let valid = try signedEvent("hello")
        let signature = try XCTUnwrap(valid.signature)
        let events = [
            try json(valid),
            try tampered(valid, field: "id", value: flipLastHexDigit(valid.id)),
            try tampered(valid, field: "sig", value: flipLastHexDigit(signature)),
            try tampered(valid, field: "content", value: "forged"),
            try tampered(valid, field: "pubkey", value: KeyPair.test2Pubkey)
        ]
        return (valid, events)
    }

    func testHistoryResponseDropsForgedEvents() throws {
        let (valid, events) = try validAndForgedEvents()
        let response = try decode(
            ChatMessageHistoryResponseData.self,
            ["events": events, "nextSince": 123]
        )
        XCTAssertEqual(response.events.count, 5)

        let verified = response.droppingInvalidEvents(verifier: ReceivedEventVerifier())

        XCTAssertEqual(verified.events.map(\.id), [valid.id])
        XCTAssertEqual(verified.nextSince, 123)
    }

    func testEventSyncResponseDropsForgedEvents() throws {
        let (valid, events) = try validAndForgedEvents()
        let response = try decode(
            ChatMessageEventSyncResponseData.self,
            ["events": events, "hasMore": true, "nextSince": 456]
        )

        let verified = response.droppingInvalidEvents(verifier: ReceivedEventVerifier())

        XCTAssertEqual(verified.events.map(\.id), [valid.id])
        // Paging is left as the server sent it, so a forged event does not end paging early.
        XCTAssertTrue(verified.hasMore)
        XCTAssertEqual(verified.nextSince, 456)
    }

    func testMessageSyncResponseDropsForgedEventsInEveryChat() throws {
        let (valid, events) = try validAndForgedEvents()
        let response = try decode(
            ChatMessageSyncResponseData.self,
            [
                "requestId": "r",
                "page": 1,
                "totalPages": 2,
                "hasMore": true,
                "nextSince": 789,
                "list": [
                    ["chatId": channelId, "unreadCount": 4, "eventList": events],
                    ["chatId": "other", "unreadCount": 1, "eventList": Array(events.dropFirst())]
                ]
            ]
        )

        let verified = response.droppingInvalidEvents(verifier: ReceivedEventVerifier())

        XCTAssertEqual(verified.list.map { $0.eventList.map(\.id) }, [[valid.id], []])
        XCTAssertEqual(verified.list.map(\.unreadCount), [4, 1])
        XCTAssertEqual(verified.list.map(\.chatId), [channelId, "other"])
        XCTAssertEqual(verified.requestId, "r")
        XCTAssertEqual(verified.page, 1)
        XCTAssertEqual(verified.totalPages, 2)
        XCTAssertTrue(verified.hasMore)
        XCTAssertEqual(verified.nextSince, 789)
    }
}
