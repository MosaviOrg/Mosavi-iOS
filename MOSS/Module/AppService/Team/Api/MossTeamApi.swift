//
//  MossTeamApi.swift
//  MOSS
//

import MossClientNet

import Moya

class MossTeamApi: EncryptedMossApiTarget {
    enum ApiType {
        case getTeamInfo
        case getSessionMessages(sessionId: String, since: Int? = nil, limit: Int = 20, order: ApiServiceOrder = .desc)
    }

    let type: ApiType

    init(type: ApiType) {
        self.type = type
    }

    override var path: String {
        switch type {
        case .getTeamInfo:
            return "/sessions-api/v1/sessions/team/profile"
        case .getSessionMessages(let sessionId, _, _, _):
            return "/sessions-api/v1/sessions/\(sessionId)/messages"
        }
    }

    override var method: Moya.Method {
        switch type {
        case .getTeamInfo, .getSessionMessages:
            return .get
        }
    }

    override var task: Moya.Task {
        switch type {
        case .getTeamInfo:
            return .requestPlain
        case .getSessionMessages(_, let since, let limit, let order):
            var params: [String: Any] = ["limit": limit, "order": order]
            if let since = since {
                params["since"] = since
            }
            // ?since=1&limit=20&order=desc
            return .requestParameters(parameters: params, encoding: URLEncoding.queryString)
        }
    }
}
