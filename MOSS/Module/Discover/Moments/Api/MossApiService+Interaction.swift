//
//  MossApiService+Interaction.swift
//  MOSS
//

import MossClientNet

import MossNostrKit

extension MossApiService {
    /// Like a Moments post
    /// - Parameters:
    /// - id: Post ID
    func likeMomentPost(id: String, event: NostrEvent) async throws -> MomentsPostLike {
        let params = MomentsEventParams(event: event)
        let api = MossMomentsApi(type: .likePost(postID: id, params: params))
        return try await fetchData(api)
    }

    /// Comment on a Moments post
    /// - Parameters:
    ///  - id: Post ID
    ///  - replyID: ID of the comment being replied to
    func replyMomentPost(id: String, replyID: String? = nil, event: NostrEvent) async throws -> MomentsPostReply {
        let params = MomentsEventParams(event: event)
        let api = MossMomentsApi(type: .replyPost(postID: id, replyID: replyID, params: params))
        return try await fetchData(api)
    }

    /// Unlike a Moments post
    /// - Parameters:
    /// - id: Post ID
    /// - likeID: Like ID
    func unlikeMomentPost(id: String, likeID: String) async throws {
        let api = MossMomentsApi(type: .unlikePost(postID: id, likeID: likeID))
        return try await execute(api)
    }

    /// Delete a comment on a Moments post
    /// - Parameters:
    /// - id: Post ID
    /// - replyID: Comment ID
    func deleteMomentReply(id: String, replyID: String) async throws {
        let api = MossMomentsApi(type: .deleteReply(postID: id, replyID: replyID))
        return try await execute(api)
    }

    /// Get the comment list of a Moments post
    /// - Parameters:
    /// - id: Post ID
    /// - cursor: Paging cursor
    /// - limit: Items per page; default 100
    func fetchReplyList(id: String, cursor: String = "", limit: Int = 100) async throws -> MomentsPostReplyList {
        let params = MomentsListParams(cursor: cursor, direction: .next, limit: limit)
        let api = MossMomentsApi(type: .replyList(postID: id, params: params))
        return try await fetchData(api)
    }
}
