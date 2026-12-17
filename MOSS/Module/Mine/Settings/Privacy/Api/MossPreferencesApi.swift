//
//  MossPreferencesApi.swift
//  MOSS
//

import MossClientNet

import Moya

class MossPreferencesApi: MossApiTarget {
    enum ApiType {
        case getMyPreferences
        case updateMyPreferences(params: UserPreferencesUpdateParams)
    }

    let type: ApiType

    init(type: ApiType) {
        self.type = type
    }

    override var path: String {
        return "/api/v1/me/preferences"
    }

    override var method: Moya.Method {
        switch type {
        case .getMyPreferences:
            return .get
        case .updateMyPreferences:
            return .put
        }
    }

    override var task: Moya.Task {
        switch type {
        case .getMyPreferences:
            return .requestPlain
        case .updateMyPreferences(let params):
            return .requestJSONEncodable(params)
        }
    }
}
