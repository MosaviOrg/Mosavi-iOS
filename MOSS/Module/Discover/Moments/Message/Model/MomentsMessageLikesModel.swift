//
//  MomentsMessageLikesModel.swift
//  MOSS
//

/// Interaction message like model
import MossClientDB

class MomentsMessageLikesModel: MomentsMessageModel {
    let data: MomentsPostLike

    override var modelID: String {
        return data.likeId
    }

    override var cellHeight: CGFloat {
        return MomentsMessageBaseUI.cellHeight(with: MomentsMessageBaseUI.likesIconSize)
    }

    init(post: MomentsPost, likes: MomentsPostLike) {
        self.data = likes
        super.init(post: post)

        self.interactionDate = Date(timeIntervalSince1970: TimeInterval(likes.publishedAt) / 1000.0)
        self.interactionPubkey = likes.authorPubkey
    }

    convenience init?(with entity: MomentsInteractionEntity) throws {
        let post = try entity.post.parse(to: MomentsPost.self)
        let likes = try entity.likes?.parse(to: MomentsPostLike.self)
        guard let likes else {
            return nil
        }

        self.init(post: post, likes: likes)
        self.insertedAt = entity.insertedAt
    }
}
