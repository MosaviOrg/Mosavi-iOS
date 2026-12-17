//
//  GetRelayInfoTests.swift
//  MOSSTests
//

import Moya
import XCTest
import MossNostrKit

final class GetRelayInfoTests: XCTestCase {

    private var getRelayInfoExpectation: XCTestExpectation?
    func testGetRelayInfo() throws {
//        getRelayInfoExpectation = expectation(description: "get_relay_info")
//        let relayUrls = RelayUrls()
//        GetRelayInfo.fetch(relayURL: relayUrls.damus) {
//            result in
//            switch result {
//            case .success(let relayInfo):
//                print("---testGetRelayInfo success relayInfo: \(relayInfo)")
//                self.getRelayInfoExpectation?.fulfill()
//            case .failure(let error):
//                print("---testGetRelayInfo failure error: \(error)")
//            }
//        }
//        waitForExpectations(timeout: 5)
    }

    func testRelayInfo() throws {
        let relayInfoStr: String = """
            {
                "name": "nostr.test",
                "description": "Nostr Test",
                "pubkey": "test-pubkey",
                "contact": "mailto:somebody@nostr.test",
                "supported_nips": [
                    1,
                    2,
                    4,
                    9
                ],
                "supported_nip_extensions": [
                    "11a"
                ],
                "software": "git+https://github.com/Cameri/nostream.git",
                "version": "1.25.2",
                "icon": "https://relay.example.com/icon.png",
                "limitation": {
                    "max_message_length": 16384,
                    "max_subscriptions": 20,
                    "max_filters": 100,
                    "max_limit": 5000,
                    "max_subid_length": 100,
                    "max_event_tags": 100,
                    "max_content_length": 8196,
                    "min_pow_difficulty": 30,
                    "auth_required": true,
                    "payment_required": true,
                    "restricted_writes": true,
                    "created_at_lower_limit": 31536000,
                    "created_at_upper_limit": 3
                },
                "retention": [
                    { "kinds": [0, 1, [5, 7], [40, 49]], "time": 3600 },
                    { "kinds": [[40000, 49999]], "time": 100 },
                    { "kinds": [[30000, 39999]], "count": 1000 },
                    { "time": 3600, "count": 10000 }
                ],
                "language_tags": [ "en", "es" ],
                "tags": [ "sfw-only", "bitcoin-only", "anime" ],
                "posting_policy": "https://nostr.test/posting-policy.html",
                "relay_countries": [ "CA", "US" ],
                "payments_url": "https://nostr.test/invoices",
                "fees": {
                    "admission": [{ "amount": 1000000, "unit": "msats" }],
                    "subscription": [{ "amount": 5000000, "unit": "msats", "period": 2592000 }],
                    "publication": [{ "kinds": [4], "amount": 100, "unit": "msats" }],
                }
            }
            """
        let jsonData = relayInfoStr.data(using: .utf8)!
        let info = try? JSONDecoder().decode(RelayInfo.self, from: jsonData)
        guard let info else {
            XCTFail("decode relay info failed")
            return
        }
        print("--- \(String(describing: info))")
        XCTAssertEqual(info.name, "nostr.test")
        XCTAssertEqual(info.description, "Nostr Test")
        XCTAssertEqual(info.pubkey, "test-pubkey")
        XCTAssertEqual(info.contact, "mailto:somebody@nostr.test")
        XCTAssertEqual(info.supportedNips, [1, 2, 4, 9])
        XCTAssertEqual(info.software, "git+https://github.com/Cameri/nostream.git")
        XCTAssertEqual(info.version, "1.25.2")
        XCTAssertEqual(info.icon, "https://relay.example.com/icon.png")

        XCTAssertEqual(info.paymentsUrl, "https://nostr.test/invoices")
        XCTAssertEqual(info.postingPolicy, "https://nostr.test/posting-policy.html")
        XCTAssertEqual(info.tags, ["sfw-only", "bitcoin-only", "anime"])

        XCTAssertEqual(info.limitation?.maxMessageLength, 16384)
        XCTAssertEqual(info.limitation?.maxSubscriptions, 20)
        XCTAssertEqual(info.limitation?.maxFilters, 100)
        XCTAssertEqual(info.limitation?.maxLimit, 5000)
        XCTAssertEqual(info.limitation?.maxSubidLength, 100)
        XCTAssertEqual(info.limitation?.maxEventTags, 100)
        XCTAssertEqual(info.limitation?.maxContentLength, 8196)
        XCTAssertEqual(info.limitation?.minPowDifficulty, 30)
        XCTAssertEqual(info.limitation?.authRequired, true)
        XCTAssertEqual(info.limitation?.paymentRequired, true)
        XCTAssertEqual(info.limitation?.restrictedWrites, true)
        XCTAssertEqual(info.limitation?.createdAtLowerLimit, 31_536_000)
        XCTAssertEqual(info.limitation?.createdAtUpperLimit, 3)

        let admissionFee = try XCTUnwrap(info.fees?.admission?.first)
        XCTAssertEqual(admissionFee.amount, 1_000_000)
        XCTAssertEqual(admissionFee.unit, "msats")
        XCTAssertNil(admissionFee.period)
        XCTAssertNil(admissionFee.kinds)

        let subscriptionFee = try XCTUnwrap(info.fees?.subscription?.first)
        XCTAssertEqual(subscriptionFee.amount, 5_000_000)
        XCTAssertEqual(subscriptionFee.unit, "msats")
        XCTAssertEqual(subscriptionFee.period, 2_592_000)
        XCTAssertNil(subscriptionFee.kinds)

        let publicationFee = try XCTUnwrap(info.fees?.publication?.first)
        XCTAssertEqual(publicationFee.amount, 100)
        XCTAssertEqual(publicationFee.unit, "msats")
        XCTAssertNil(publicationFee.period)
        XCTAssertEqual(publicationFee.kinds, [4])
    }
}
