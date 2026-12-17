//
//  MossApiResponse+Moments.swift
//  MOSS
//

import MossClientDB
import MossNostrKit

struct MomentsPrivacySettings: Codable {
    // Moments background image URL
    let momentsBackgroundUrl: String
    // Default number of days visible to friends
    let defaultFriendsViewScopeDays: Int
    // Whether strangers can view the latest 10
    let strangersCanViewLastTen: Bool
}

struct MomentsSquareResponse: Codable {
    let postList: [MomentsPost]
}

/// Moments post
struct MomentsPost: Codable {
    let postId: String
    let publishedAt: Int64
    let authorPubkey: String
    let content: String
    let mediaList: [MomentsPostMediaItem]

    /// option properties
    let likeList: [MomentsPostLike]?
    let likesCount: Int?
    let replyList: [MomentsPostReply]?
    let repliesCount: Int?

    var deletedAt: Int64?

    func transformToPostEntity() -> PostEntity {
        // Likes
        let likesList = likeList?.map { $0.transformToLikesEntity(for: postId) } ?? []
        // Replies
        let replyList = replyList?.map { $0.transformToReplyEntity(for: postId) } ?? []

        return PostEntity(
            postId: postId,
            publishedAt: publishedAt,
            authorPubkey: authorPubkey,
            content: content,
            mediaList: mediaList,
            likesCount: likesCount,
            repliesCount: repliesCount,
            likesList: likesList,
            replyList: replyList
        )
    }
}

/// Post comment list
struct MomentsPostReplyList: Codable {
    let postId: String
    let replyList: [MomentsPostReply]?
    let hasMore: Bool
    let nextCursor: String?
}

/// Reply to a Moments post
struct MomentsPostReply: Codable {
    let replyId: String
    /// Replier pubkey
    let authorPubkey: String
    let content: String
    let mediaList: [MomentsPostMediaItem]
    /// Pubkey of the user being replied to
    let replyToPubkey: String?
    let publishedAt: Int64

    /// Time the comment was deleted
    var deletedAt: Int64?
    /// Whether it counts as an unread message
    var isSelfInvolved: Bool?

    func transformToReplyEntity(for postId: String) -> PostReplyEntity {
        return PostReplyEntity(
            replyId: replyId,
            postId: postId,
            authorPubkey: authorPubkey,
            replyToPubkey: replyToPubkey,
            content: content,
            mediaList: mediaList,
            publishedAt: publishedAt
        )
    }
}

/// Post like
struct MomentsPostLike: Codable {
    let likeId: String
    let authorPubkey: String
    let publishedAt: Int

    /// Time the like was removed
    var deletedAt: Int64?
    /// Whether it counts as an unread message
    var isSelfInvolved: Bool?

    func transformToLikesEntity(for postId: String) -> PostLikesEntity {
        return PostLikesEntity(
            postId: postId,
            likeId: likeId,
            authorPubkey: authorPubkey,
            publishedAt: publishedAt
        )
    }
}

struct MomentsPreviewResponse: Codable {
    let mediaList: [MomentsPostMediaItem]
}

/// Interaction message list
struct MomentsInteractionMessageResponse: Codable {
    let list: [MomentsInteractionMessageItem]
}

struct MomentsInteractionMessageItem: Codable {
    let rootPost: MomentsPost
    let likePost: MomentsPostLike?
    let replyPost: MomentsPostReply?
}
