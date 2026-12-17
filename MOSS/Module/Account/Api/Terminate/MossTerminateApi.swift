//
//  MossTerminateApi.swift
//  MOSS
//

import MossClientNet
import Moya
import MossNostrKit

class MossTerminateApi: EncryptedMossApiTarget {
    struct TerminateParams: Encodable {
        let event: NostrEvent
    }

    enum ApiType {
        case terminate(params: TerminateParams)
    }

    let apiType: ApiType
    init(apiType: ApiType) {
        self.apiType = apiType
    }

    override var method: Moya.Method {
        return .post
    }

    override var path: String {
        return "/api/v1/user/terminate"
    }

    override var task: Task {
        switch apiType {
        case .terminate(let params):
            return .requestJSONEncodable(params)
        }
    }
}
