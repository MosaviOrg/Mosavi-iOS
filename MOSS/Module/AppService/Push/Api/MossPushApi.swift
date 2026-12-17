//
//  MossPushApi.swift
//  MOSS
//

import MossClientNet

import Moya

class MossPushApi: MossApiTarget {
    enum ApiType {
        case upsertUserProfile(params: UpsertUserProfileParams)
        case pushMessage(params: PushMessageParams)
        case deleteToken(params: DeleteTokenParams)
        case upsertMute(params: PushMuteParams)
    }

    let type: ApiType

    init(type: ApiType) {
        self.type = type
    }

    override var path: String {
        switch type {
        case .upsertUserProfile:
            return "/upsertUserProfile"
        case .pushMessage:
            return "/pushMessage"
        case .deleteToken:
            return "/deleteToken"
        case .upsertMute:
            return "/upsertMute"
        }
    }

    override var method: Moya.Method {
        switch type {
        case .upsertUserProfile, .pushMessage, .upsertMute:
            return .post
        case .deleteToken:
            return .delete
        }
    }

    override var task: Moya.Task {
        switch type {
        case .upsertUserProfile(let params):
            return .requestJSONEncodable(params)
        case .pushMessage(let params):
            return .requestJSONEncodable(params)
        case .deleteToken(let params):
            return .requestJSONEncodable(params)
        case .upsertMute(let params):
            return .requestJSONEncodable(params)
        }
    }
}
