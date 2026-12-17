//
//  MossProfileApi.swift
//  MOSS
//

import MossClientNet

import Moya

class MossProfileApi: MossApiTarget {
    enum ApiType {
        case createMyProfile(params: UserProfileRequestParams)
        case updateMyProfile(params: UserProfileRequestParams)
    }

    let type: ApiType

    init(type: ApiType) {
        self.type = type
    }

    override var path: String {
        return "/api/v1/me/profile"
    }

    override var method: Moya.Method {
        switch type {
        case .createMyProfile:
            return .post
        case .updateMyProfile:
            return .put
        }
    }

    override var task: Moya.Task {
        switch type {
        case .createMyProfile(let params):
            return .requestJSONEncodable(params)
        case .updateMyProfile(let params):
            return .requestJSONEncodable(params)
        }
    }
}
