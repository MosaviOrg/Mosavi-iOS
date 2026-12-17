//
//  MomentsInteractionData.swift
//  MOSS
//

enum MomentsInteractionData: Decodable {
    case post(postId: String, post: MomentsPost)
    case likes(postId: String, post: MomentsPost, likes: MomentsPostLike)
    case reply(postId: String, post: MomentsPost, reply: MomentsPostReply)
    case unknown(type: String)

    enum CodingKeys: String, CodingKey {
        case type
        case postId
        case post
        case like
        case reply
    }

    enum DataType: String {
        case like
        case reply
        case post
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let type = try container.decode(String.self, forKey: .type)
        let postId = try container.decode(String.self, forKey: .postId)
        let dataType = DataType(rawValue: type)

        switch dataType {
        case .like:
            let post = try container.decode(MomentsPost.self, forKey: .post)
            let likes = try container.decode(MomentsPostLike.self, forKey: .like)
            self = .likes(postId: postId, post: post, likes: likes)

        case .reply:
            let post = try container.decode(MomentsPost.self, forKey: .post)
            let reply = try container.decode(MomentsPostReply.self, forKey: .reply)
            self = .reply(postId: postId, post: post, reply: reply)

        case .post:
            let post = try container.decode(MomentsPost.self, forKey: .post)
            self = .post(postId: postId, post: post)

        default:
            self = .unknown(type: type)
        }
    }
}

extension MomentsInteractionData: CustomStringConvertible {
    var description: String {
        switch self {
        case .post(let postId, let post):
            return "Post - Post ID: \(postId), Post: \(post)"
        case .likes(let postId, let post, let likes):
            return "Likes - Post ID: \(postId), Post: \(post), Likes: \(likes)"
        case .reply(let postId, let post, let reply):
            return "Reply - Post ID: \(postId), Post: \(post), Reply: \(reply)"
        case .unknown(let type):
            return "Unknown Notification Type: \(type)"
        }
    }
}
