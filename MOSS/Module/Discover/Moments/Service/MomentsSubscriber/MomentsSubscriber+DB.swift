//
//  MomentsSubscriber+DB.swift
//  MOSS
//

import MossClientDB

extension MomentsSubscriber {

    var momentsInteractionOpr: MomentsInteractionOpr {
        MomentsInteractionOpr.shared
    }
    // MARK: - Database

    /// Stores new interaction messages in the DB; only those with isSelfInvolved == true are stored
    internal func upsertData(_ data: [MomentsInteractionData]) {
        guard !data.isEmpty else {
            return
        }
        let now = Int64(Date().currentTimeMillis)
        var entities: [(entity: MomentsInteractionEntity, isDeleted: Bool)] = []
        for (index, item) in data.enumerated() {
            switch item {
            case .likes(_, let post, let likes):
                if likes.isSelfInvolved == true, let entity = toEntity(post: post, likes: likes) {
                    entity.insertedAt = now + Int64(index)  // Ensure insertion times increase
                    entities.append((entity: entity, isDeleted: likes.deletedAt != nil))
                }

            case .reply(_, let post, let reply):
                if reply.isSelfInvolved == true, let entity = toEntity(post: post, reply: reply) {
                    entity.insertedAt = now + Int64(index)  // Ensure insertion times increase
                    entities.append((entity: entity, isDeleted: reply.deletedAt != nil))
                }

            default:
                break
            }
        }

        try? momentsInteractionOpr.upsert(entities)
    }

    private func toEntity(post: MomentsPost, likes: MomentsPostLike? = nil, reply: MomentsPostReply? = nil) -> MomentsInteractionEntity? {
        guard let postString = post.toJsonString() else {
            return nil
        }

        if let likes, let likesString = likes.toJsonString() {
            let entity = MomentsInteractionEntity(
                postId: post.postId,
                id: likes.likeId,
                authorPubkey: likes.authorPubkey,
                type: MomentsInteractionData.DataType.like.rawValue,
                post: postString,
                likes: likesString
            )
            return entity
        }

        if let reply, let replyString = reply.toJsonString() {
            let entity = MomentsInteractionEntity(
                postId: post.postId,
                id: reply.replyId,
                authorPubkey: reply.authorPubkey,
                type: MomentsInteractionData.DataType.reply.rawValue,
                post: postString,
                reply: replyString
            )
            return entity
        }
        return nil
    }
}
