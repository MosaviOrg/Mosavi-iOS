//
//  ChatApiMessageResponse.swift
//  MOSS
//

import Foundation
import MossClientRelay
import MossNostrKit

/// Response data for the aggregated chat message sync.
struct ChatMessageSyncResponseData: Codable {
    let requestId: String
    let page: Int
    let totalPages: Int
    let hasMore: Bool
    /// nextSince is a millisecond timestamp.
    let nextSince: Int64
    let list: [ChatMessageSyncItem]
}

struct ChatMessageSyncItem: Codable {
    let chatId: String
    let unreadCount: Int
    let lastEventAt: Int64?
    let lastEventId: String?
    let eventList: [NostrEvent]
}

/// Response data for incremental chat message event sync.
struct ChatMessageEventSyncResponseData: Codable {
    let events: [NostrEvent]
    let hasMore: Bool
    /// nextSince is a millisecond timestamp.
    let nextSince: Int64
}

/// Response data for the chat history query.
struct ChatMessageHistoryResponseData: Codable {
    let events: [NostrEvent]
    /// nextSince is a millisecond timestamp.
    let nextSince: Int64
}

// MARK: - Event verification

// Paging fields (hasMore, nextSince, ...) are kept as the server sent them, so dropping a forged
// event never ends paging early or skips a page.

extension ChatMessageSyncResponseData {
    func droppingInvalidEvents(verifier: ReceivedEventVerifier = .shared) -> Self {
        ChatMessageSyncResponseData(
            requestId: requestId,
            page: page,
            totalPages: totalPages,
            hasMore: hasMore,
            nextSince: nextSince,
            list: list.map { $0.droppingInvalidEvents(verifier: verifier) }
        )
    }
}

extension ChatMessageSyncItem {
    func droppingInvalidEvents(verifier: ReceivedEventVerifier = .shared) -> Self {
        ChatMessageSyncItem(
            chatId: chatId,
            unreadCount: unreadCount,
            lastEventAt: lastEventAt,
            lastEventId: lastEventId,
            eventList: FetchedEventFilter.validEvents(eventList, source: "chatMessageSync", verifier: verifier)
        )
    }
}

extension ChatMessageEventSyncResponseData {
    func droppingInvalidEvents(verifier: ReceivedEventVerifier = .shared) -> Self {
        ChatMessageEventSyncResponseData(
            events: FetchedEventFilter.validEvents(events, source: "chatMessageEventSync", verifier: verifier),
            hasMore: hasMore,
            nextSince: nextSince
        )
    }
}

extension ChatMessageHistoryResponseData {
    func droppingInvalidEvents(verifier: ReceivedEventVerifier = .shared) -> Self {
        ChatMessageHistoryResponseData(
            events: FetchedEventFilter.validEvents(events, source: "chatMessageHistory", verifier: verifier),
            nextSince: nextSince
        )
    }
}
