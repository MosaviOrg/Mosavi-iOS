//
//  MossRelationsApi.swift
//  MOSS
//

import MossClientNet
import Moya

class MossRelationsApi: EncryptedMossApiTarget {
    enum ApiType {
        case updateRelations(friendRelations: [MomentsRelations], blockedRelations: [MomentsRelations], action: MomentsRelationsAction)
    }

    let type: ApiType

    init(type: ApiType) {
        self.type = type
    }

    override var path: String {
        switch type {
        case .updateRelations:
            return "/v1/moments/privacy/relations"
        }
    }

    override var method: Moya.Method {
        switch type {
        case .updateRelations:
            return .post
        }
    }

    override var task: Moya.Task {
        switch type {
        case .updateRelations(let friendRelations, let blockedRelations, let action):
            let params = UpdateRelationsParams(
                friendRelations: friendRelations,
                blockRelations: blockedRelations,
                method: action
            )
            return .requestJSONEncodable(params)
        }
    }
}
