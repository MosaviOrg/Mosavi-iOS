//
//  MossApiService+Chat.swift
//  MOSS
//

import MossClientNet
import MossClientRelay

// The events in these responses come over HTTP instead of a relay, so their id and signature
// are verified here, before any caller converts, stores or publishes them.
extension MossApiService {
    // MARK: - Chat Message Sync

    /// Fetches the latest channel messages and unread counts in one aggregated request.
    func chatMessageSync(params: ChatMessageSyncRequestParams) async throws -> ChatMessageSyncResponseData {
        let api = MossChatApi(type: .messageSync(params: params))
        let data: ChatMessageSyncResponseData = try await fetchData(api)
        return data.droppingInvalidEvents()
    }

    /// Incrementally syncs message events for channels the user has joined.
    func chatMessageEventSync(params: ChatMessageEventSyncRequestParams) async throws -> ChatMessageEventSyncResponseData {
        let api = MossChatApi(type: .messageEventSync(params: params))
        let data: ChatMessageEventSyncResponseData = try await fetchData(api)
        return data.droppingInvalidEvents()
    }

    /// Queries the message history of a given channel.
    func chatMessageHistory(params: ChatMessageHistoryRequestParams) async throws -> ChatMessageHistoryResponseData {
        let api = MossChatApi(type: .messageHistory(params: params))
        let data: ChatMessageHistoryResponseData = try await fetchData(api)
        return data.droppingInvalidEvents()
    }
}
