//
//  MomentsPostNotification.swift
//  MOSS
//

import MossClientDB

enum MomentsPostUserInfoKey {
    static let entity = "entity"
    static let likeID = "likeID"
    static let replyID = "replyID"
}

extension Notification.Name {
    /// A Moments post was deleted
    /// - object: postID: String
    /// - Note: The ``PostEntity`` already deleted from database
    static let momentsPostDidDelete = Notification.Name("MomentsPostDidDelete")

    /// A Moments post was liked
    /// - object: postID: String
    /// - userInfo: [entity: ``PostLikesEntity``]
    /// - Note: The ``PostLikesEntity`` already saved to database
    static let momentsPostDidLike = Notification.Name("MomentsPostDidLike")

    /// A Moments post was unliked
    /// - object: postID: String
    /// - userInfo: [likeID: String]
    /// - Note: The ``PostLikesEntity`` already deleted from database
    static let momentsPostDidUnlike = Notification.Name("MomentsPostDidUnlike")

    /// A Moments post was commented on
    /// - object: postID: String
    /// - userInfo: [entity: ``PostReplyEntity``]
    /// - Note: The ``PostReplyEntity`` already saved to database
    static let momentsPostDidReply = Notification.Name("MomentsPostDidReply")

    /// A comment on a Moments post was deleted
    /// - object: postID: String
    /// - userInfo: [replyID: String]
    /// - Note: The ``PostReplyEntity`` already deleted from database
    static let momentsPostDidDeleteReply = Notification.Name("MomentsPostDidDeleteReply")

    /// The interaction state of a Moments post was updated
    /// - object: data: MomentsSubscriber.InteractionData or nil
    static let momentsInteractionDidUpdate = Notification.Name("MomentsInteractionDidUpdate")

    /// New Moments posts were updated
    /// - object: post: MomentsPost?
    static let momentsNewPostDidUpdate = Notification.Name("momentsNewPostDidUpdate")
}
