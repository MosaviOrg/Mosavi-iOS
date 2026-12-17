//
//  MossMomentsApi.swift
//  MOSS
//

import MossClientNet
import Moya
import MossNostrKit

class MossMomentsApi: EncryptedMossApiTarget {
    let type: ApiType

    init(type: ApiType) {
        self.type = type
    }

    override var path: String {
        switch type {
        case .privacySettings, .updatePrivacySettings:
            return "/v1/moments/privacy/settings"
        case .publishPost:
            return "/v1/moments/posts"
        case .deletePost(let postID):
            return "/v1/moments/posts/\(postID)"
        case .squarePostList:
            return "/v1/moments/square/feed"
        case .userPostList:
            return "/v1/moments/square/user"
        case .postDetail(let postID):
            return "/v1/moments/posts/\(postID)"
        case .momentsPreview:
            return "/v1/moments/preview"
        case .likePost(let postID, _):
            return "/v1/moments/posts/interactions/\(postID)"
        case .unlikePost(_, let likeID):
            return "/v1/moments/posts/interactions/\(likeID)"
        case .replyPost(let postID, let replyID, _):
            if let replyID {
                return "/v1/moments/posts/interactions/\(postID)/\(replyID)"
            }
            return "/v1/moments/posts/interactions/\(postID)"
        case .deleteReply(_, let replyID):
            return "/v1/moments/posts/interactions/\(replyID)"
        case .replyList(let postID, _):
            return "/v1/moments/posts/interactions/\(postID)"
        }
    }

    override var method: Moya.Method {
        switch type {
        case .updatePrivacySettings, .publishPost, .likePost, .replyPost:
            return .post
        case .deletePost, .unlikePost, .deleteReply:
            return .delete
        default:
            return .get
        }
    }

    override var task: Moya.Task {
        switch type {
        case .privacySettings(let pubkey):
            let params: [String: Any] = [
                "targetPubkey": pubkey
            ]
            return .requestParameters(parameters: params, encoding: URLEncoding.queryString)
        case .updatePrivacySettings(let params):
            return .requestJSONEncodable(params)
        case .publishPost(let params):
            return .requestJSONEncodable(params)
        case .deletePost:
            return .requestPlain
        case .squarePostList(let params):
            let params: [String: Any] = [
                "cursor": params.cursor,
                "direction": params.direction.rawValue,
                "limit": params.limit
            ]
            return .requestParameters(parameters: params, encoding: URLEncoding.queryString)
        case .userPostList(let pubkey, let params):
            let params: [String: Any] = [
                "targetPubkey": pubkey,
                "cursor": params.cursor,
                "direction": params.direction.rawValue,
                "limit": params.limit
            ]
            return .requestParameters(parameters: params, encoding: URLEncoding.queryString)
        case .momentsPreview(let pubkey):
            let params: [String: Any] = [
                "targetPubkey": pubkey
            ]
            return .requestParameters(parameters: params, encoding: URLEncoding.queryString)
        case .postDetail:
            return .requestPlain
        case .likePost(_, let params):
            return .requestJSONEncodable(params)
        case .unlikePost:
            return .requestPlain
        case .replyPost(_, _, let params):
            return .requestJSONEncodable(params)
        case .deleteReply:
            return .requestPlain
        case .replyList(_, let params):
            let params: [String: Any] = [
                "cursor": params.cursor,
                "direction": params.direction.rawValue,
                "limit": params.limit
            ]
            return .requestParameters(parameters: params, encoding: URLEncoding.queryString)
        }
    }
}
