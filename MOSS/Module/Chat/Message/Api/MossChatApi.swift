//
//  MossChatApi.swift
//  MOSS
//

import MossClientNet
import Moya

/// Chat message APIs.
class MossChatApi: EncryptedMossApiTarget, LoggingTargetType {
    enum ApiType {
        case messageSync(params: ChatMessageSyncRequestParams)
        case messageEventSync(params: ChatMessageEventSyncRequestParams)
        case messageHistory(params: ChatMessageHistoryRequestParams)
    }

    let type: ApiType

    var shouldLogging: Bool { true }

    init(type: ApiType) {
        self.type = type
    }

    override var path: String {
        switch type {
        case .messageSync:
            return "/api/v1/chat/me/inbox"
        case .messageEventSync:
            return "/api/v1/chat/me/events/sync"
        case .messageHistory:
            return "/api/v1/chat/me/messages"
        }
    }

    override var method: Moya.Method {
        switch type {
        case .messageSync:
            return .post
        case .messageEventSync, .messageHistory:
            return .get
        }
    }

    override var task: Moya.Task {
        switch type {
        case .messageSync(let params):
            return .requestJSONEncodable(params)
        case .messageEventSync(let params):
            return .requestParameters(
                parameters: params.queryParameters,
                encoding: URLEncoding.queryString
            )
        case .messageHistory(let params):
            return .requestParameters(
                parameters: params.queryParameters,
                encoding: URLEncoding.queryString
            )
        }
    }
}
