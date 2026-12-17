//
//  MomentsSubscriber+Interation.swift
//  MOSS
//

import MossClientDB

extension MomentsSubscriber {
    var postOpr: PostOpr {
        PostOpr.shared
    }

    var postLikesOpr: PostLikesOpr {
        PostLikesOpr.shared
    }

    var postReplyOpr: PostReplyOpr {
        PostReplyOpr.shared
    }

    // MARK: - handler

    internal func addPost(post: MomentsPost) {
        if post.authorPubkey == myPubkey {
            return  // Ignore my own posts
        }
        updateNewPost(post)
    }

    internal func removePost(postID: String) {
        try? postOpr.deletePost(id: postID)

        NotificationCenter.default.post(name: .momentsPostDidDelete, object: postID)
    }

    internal func addLikes(postID: String, likes: MomentsPostLike) {
        let likesEntity = likes.transformToLikesEntity(for: postID)
        let userInfo = [MomentsPostUserInfoKey.entity: likesEntity]
        try? postLikesOpr.insert(likesEntity)
        NotificationCenter.default.post(name: .momentsPostDidLike, object: postID, userInfo: userInfo)
    }

    internal func removeLikes(postID: String, likeID: String) {
        postLikesOpr.delete(likeID)

        let userInfo = [MomentsPostUserInfoKey.likeID: likeID]
        NotificationCenter.default.post(name: .momentsPostDidUnlike, object: postID, userInfo: userInfo)
    }

    internal func addReply(postID: String, reply: MomentsPostReply) {
        let replyEntity = reply.transformToReplyEntity(for: postID)
        let userInfo = [MomentsPostUserInfoKey.entity: replyEntity]
        try? postReplyOpr.insert(replyEntity)
        NotificationCenter.default.post(name: .momentsPostDidReply, object: postID, userInfo: userInfo)
    }

    internal func removeReply(postID: String, replyID: String) {
        postReplyOpr.delete(replyID)

        let userInfo = [MomentsPostUserInfoKey.replyID: replyID]
        NotificationCenter.default.post(name: .momentsPostDidDeleteReply, object: postID, userInfo: userInfo)
    }
}
