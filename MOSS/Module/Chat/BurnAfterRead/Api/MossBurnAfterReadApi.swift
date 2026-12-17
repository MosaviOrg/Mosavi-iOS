//
//  MossBurnAfterReadApi.swift
//  MOSS
//

import MossClientNet
import Moya

class MossBurnAfterReadApi: EncryptedMossApiTarget {
    enum ApiType {
        case readBARMessages(params: [BurnAfterReadParameters])
        case updateBARSettings(params: BARSettingsParameters)
        case queryBARStatus(params: [String])
    }

    let type: ApiType

    init(type: ApiType) {
        self.type = type
    }

    override var path: String {
        switch type {
        case .readBARMessages:
            return "/api/v1/dismsg/open"
        case .updateBARSettings:
            return "/api/v1/ephemeral"
        case .queryBARStatus:
            return "/api/v1/dismsg/status"
        }
    }

    override var method: Moya.Method {
        switch type {
        case .readBARMessages, .updateBARSettings, .queryBARStatus:
            return .post
        }
    }

    override var task: Moya.Task {
        switch type {
        case .readBARMessages(let params):
            let parameters = ["events": params]
            return .requestJSONEncodable(parameters)
        case .updateBARSettings(let params):
            return .requestJSONEncodable(params)
        case .queryBARStatus(let params):
            let parameters = ["events": params]
            return .requestJSONEncodable(parameters)
        }
    }
}
