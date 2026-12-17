//
//  MomentsFeedManagerDelegate.swift
//  MOSS
//

protocol MomentsFeedManagerDelegate: AnyObject {

    /// Called when the post did deleted.
    func momentsFeedManager(_ manager: MomentsFeedManager, didDeletePost postID: String)

    /// Called when the post did updated such as like/unlike/comment...
    func momentsFeedManager(_ manager: MomentsFeedManager, didUpdatePost postID: String)

    // MARK: Local

    /// Called when the local post did inserted.
    func momentsFeedManager(_ manager: MomentsFeedManager, didInsertLocalPost postID: String)

    /// Called when the local post did deleted.
    func momentsFeedManager(_ manager: MomentsFeedManager, didDeleteLocalPost postID: String)

    /// Called when the local post did updated. such as failed/retry
    func momentsFeedManager(_ manager: MomentsFeedManager, didUpdateLocalPost postID: String)

    /// Called when the local post did published.
    func momentsFeedManager(_ manager: MomentsFeedManager, didPublishLocalPost localPostID: String, postID: String)

    /// Called when the interaction data did updated.
    func momentsFeedManager(_ manager: MomentsFeedManager, didUpdateInteraction data: MomentsSubscriber.InteractionData?)
}
