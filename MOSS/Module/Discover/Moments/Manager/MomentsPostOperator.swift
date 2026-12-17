//
//  MomentsPostOperator.swift
//  MOSS
//

import MossClientNet

import MossClientDB
import MossKit
import MossNostrKit

/// Moments post interaction operator
class MomentsPostOperator: MomentsEventBuilder {
    let keyPair: KeyPair
    let apiService: MossApiService

    init(keyPair: KeyPair) {
        self.keyPair = keyPair
        self.apiService = MossApiService(keyPair: keyPair)
    }

    func deletePost(postID: String) async throws {
        do {
            try await apiService.deleteMomentPost(postID: postID)
            // API succeeded; delete local data
            try PostOpr.shared.deletePost(id: postID)
            // Post the delete notification
            NotificationCenter.default.post(name: .momentsPostDidDelete, object: postID)
            MMILog("Post operator deletePost success: \(postID)")
        } catch {
            MMELog("Post operator deletePost error: \(error)")
            throw error
        }
    }

    // MARK: - Like

    /// After liking a post, refresh the UI first and then call the API; build the Event for local display
    func buildPostLikeEvent(postID: String) -> NostrEvent? {
        do {
            let event = try buildLikesEvent(keyPair: keyPair, postID: postID)
            return event
        } catch {
            MMELog("Post operator buildPostLikeEvent error: \(error), postID: \(postID)")
            return nil
        }
    }

    /// Like a post
    /// - Parameters:
    ///  - postID: Post ID
    ///  - event: Optional; pass a pre-built Event to send the request
    func likePost(postID: String, likeEvent: NostrEvent? = nil) async throws {
        do {
            let event: NostrEvent
            if let likeEvent {
                event = likeEvent
            } else {
                event = try buildLikesEvent(keyPair: keyPair, postID: postID)
            }
            let result = try await apiService.likeMomentPost(id: postID, event: event)
            // API succeeded; save local data
            let likesEntity = result.transformToLikesEntity(for: postID)
            try PostLikesOpr.shared.insert(likesEntity)
            // Post the like notification
            let userInfo = [MomentsPostUserInfoKey.entity: likesEntity]
            NotificationCenter.default.post(name: .momentsPostDidLike, object: postID, userInfo: userInfo)
            MMILog("Post operator likePost success: \(postID), likesID: \(result.likeId)")
        } catch {
            MMELog("Post operator likePost error: \(error), postID: \(postID)")
            throw error
        }
    }

    /// Unlike a post
    func unlikePost(postID: String, likeID: String) async throws {
        do {
            try await apiService.unlikeMomentPost(id: postID, likeID: likeID)
            // API succeeded; delete local data
            PostLikesOpr.shared.delete(likeID)
            // Post the unlike notification
            let userInfo = [MomentsPostUserInfoKey.likeID: likeID]
            NotificationCenter.default.post(name: .momentsPostDidUnlike, object: postID, userInfo: userInfo)
            MMILog("Post operator unlikePost success: \(postID), likeID: \(likeID)")
        } catch {
            MMELog("Post operator unlikePost error: \(error), postID: \(postID), likeID: \(likeID)")
            throw error
        }
    }

    // MARK: - Reply

    func replyPost(
        postID: String,
        content: String,
        replyID: String? = nil,
        replyPubkey: String? = nil
    ) async throws {
        do {
            let event = try buildReplyEvent(keyPair: keyPair, postID: postID, content: content, replyID: replyID, replyPubkey: replyPubkey)
            let result = try await apiService.replyMomentPost(id: postID, replyID: replyID, event: event)
            // API succeeded; save local data
            let replyEntity = result.transformToReplyEntity(for: postID)
            try PostReplyOpr.shared.insert(replyEntity)
            // Post the comment notification
            let userInfo = [MomentsPostUserInfoKey.entity: replyEntity]
            NotificationCenter.default.post(name: .momentsPostDidReply, object: postID, userInfo: userInfo)
            MMILog("Post operator replyPost success: \(postID), replyID: \(result.replyId)")
        } catch {
            MMELog("Post operator replyPost error: \(error), postID: \(postID)")
            throw error
        }
    }

    func deleteReply(postID: String, replyID: String) async throws {
        do {
            try await apiService.deleteMomentReply(id: postID, replyID: replyID)
            // API succeeded; delete local data
            PostReplyOpr.shared.delete(replyID)
            // Post the comment deletion notification
            let userInfo = [MomentsPostUserInfoKey.replyID: replyID]
            NotificationCenter.default.post(name: .momentsPostDidDeleteReply, object: postID, userInfo: userInfo)
            MMILog("Post operator deleteReply success: \(postID), replyID: \(replyID)")
        } catch {
            MMELog("Post operator deleteReply error: \(error), postID: \(postID), replyID: \(replyID)")
            throw error
        }
    }
}
