//
//  MossVersionApi.swift
//  MOSS
//

import MossClientNet
import Moya

class MossVersionApi: EncryptedMossApiTarget {
    enum ApiType {
        case getVersion(lang: String)
    }

    let type: ApiType

    init(type: ApiType) {
        self.type = type
    }

    override var path: String {
        switch type {
        case .getVersion(let lang):
            return "/api/v1/version_update/\(lang)"
        }
    }

    override var method: Moya.Method {
        switch type {
        case .getVersion:
            return .get
        }
    }

    override var task: Moya.Task {
        switch type {
        case .getVersion:
            return .requestPlain
        }
    }
}
