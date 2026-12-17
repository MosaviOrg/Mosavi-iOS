//
//  MossSearchApi.swift
//  MOSS
//

import MossClientNet
import Moya

final class MossSearchApi: EncryptedMossApiTarget, LoggingTargetType {
    enum ApiType {
        case searchAggregate(params: SearchAggregateRequestParams)
        case searchChannelsPage(params: SearchChannelsPageRequestParams)
        case searchChannelMembers(channelId: String, params: SearchPageRequestParams)
        case searchChannelBlacklist(channelId: String, params: SearchPageRequestParams)
    }

    let type: ApiType

    var shouldLogging: Bool { true }

    init(type: ApiType) {
        self.type = type
    }

    override var path: String {
        switch type {
        case .searchAggregate:
            return "/api/v1/search"
        case .searchChannelsPage:
            return "/api/v1/search/channels"
        case .searchChannelMembers(let channelId, _):
            return "/v1/channels/\(channelId)/members/search"
        case .searchChannelBlacklist(let channelId, _):
            return "/v1/channels/\(channelId)/blacklist/search"
        }
    }

    override var method: Moya.Method {
        return .get
    }

    override var task: Moya.Task {
        switch type {
        case .searchAggregate(let params):
            return .requestParameters(
                parameters: params.queryParameters,
                encoding: URLEncoding.queryString
            )
        case .searchChannelsPage(let params):
            return .requestParameters(
                parameters: params.queryParameters,
                encoding: URLEncoding.queryString
            )
        case .searchChannelMembers(_, let params):
            return .requestParameters(
                parameters: params.queryParameters,
                encoding: URLEncoding.queryString
            )
        case .searchChannelBlacklist(_, let params):
            return .requestParameters(
                parameters: params.queryParameters,
                encoding: URLEncoding.queryString
            )
        }
    }
}
