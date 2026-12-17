//
//  ChatApiMessageRequest.swift
//  MOSS
//

import Foundation

/// Request parameters for the initial and paginated chat message sync.
struct ChatMessageSyncRequestParams: Encodable {
    let since: Int64?
    let channels: [ChatMessageSyncChannelRequest]?
    let requestId: String?
    let page: Int

    static func first(since: Int64, channels: [ChatMessageSyncChannelRequest]) -> ChatMessageSyncRequestParams {
        return ChatMessageSyncRequestParams(
            since: since,
            channels: channels,
            requestId: nil,
            page: 1
        )
    }

    static func pagination(requestId: String, page: Int) -> ChatMessageSyncRequestParams {
        return ChatMessageSyncRequestParams(
            since: nil,
            channels: nil,
            requestId: requestId,
            page: page
        )
    }
}

struct ChatMessageSyncChannelRequest: Encodable {
    /// chatId is the channel id.
    let chatId: String
    /// lastReadAt is a timestamp in seconds.
    let lastReadAt: Int64
}

/// Parameters for incremental chat message event sync.
struct ChatMessageEventSyncRequestParams {
    /// since is a millisecond timestamp.
    let since: Int64

    var queryParameters: [String: Any] {
        return [
            "since": since
        ]
    }
}

/// Direction of the chat history query.
enum ChatMessageHistoryDirection: String {
    case before
    case after
}

/// Parameters for the chat history query.
struct ChatMessageHistoryRequestParams {
    /// since is a millisecond timestamp.
    let since: Int64
    /// chatId is the channel id.
    let chatId: String
    let direction: ChatMessageHistoryDirection
    let pageSize: Int

    var queryParameters: [String: Any] {
        return [
            "since": since,
            "chatId": chatId,
            "direction": direction.rawValue,
            "pageSize": pageSize
        ]
    }
}
