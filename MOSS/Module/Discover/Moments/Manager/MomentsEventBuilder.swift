//
//  MomentsEventBuilder.swift
//  MOSS
//

import MossClientDB
import MossNostrKit

struct PublishPostContent: Codable {
    let content: String
    let mediaList: [MomentsPostMediaItem]
}

struct PostReplyContent: Codable {
    let content: String
    let mediaList: [MomentsPostMediaItem]
}

enum MomentsEventBuilderError: Error {
    case postEncodingFailed
    case replyEncodingFailed
}

protocol MomentsEventBuilder {}

extension MomentsEventBuilder {
    /// Event for publishing a post
    func buildPostEvent(
        keyPair: KeyPair,
        textContent: String,
        mediaList: [MomentsPostMediaItem] = []
    ) throws -> NostrEvent {
        let postContent = PublishPostContent(content: textContent,
                                             mediaList: mediaList)
        guard let content = postContent.toJsonString() else {
            throw MomentsEventBuilderError.postEncodingFailed
        }
        return try NostrEvent(kind: .momentsPost, content: content, signedBy: keyPair)
    }

    /// Event for liking a post
    func buildLikesEvent(keyPair: KeyPair, postID: String) throws -> NostrEvent {
        let tags: [Tag] = [
            // ["e", "<postID>", "root"]
            .event(postID, otherParameters: [TagMarker.root.rawValue])
        ]
        let event = try NostrEvent(kind: .momentsLike, content: "", tags: tags, signedBy: keyPair)
        return event
    }

    /// Creates the event for replying to a post
    /// - Parameters:
    ///   - postID: ID of the target post
    ///   - content: Reply content
    ///   - replyID: ID of the comment being replied to
    ///   - replyPubkey: Public key of the author of the comment being replied to
    func buildReplyEvent(
        keyPair: KeyPair,
        postID: String,
        content: String,
        replyID: String?,
        replyPubkey: String?
    ) throws -> NostrEvent {
        var tags: [Tag] = [
            // ["e", "<postID>", "root"]
            .event(postID, otherParameters: [TagMarker.root.rawValue])
        ]
        if let replyID, let replyPubkey {
            // ["e", "<replyID>", "reply"]
            tags.append(.event(replyID, otherParameters: [TagMarker.reply.rawValue]))
            // ["p", "<replyPubkey>", "reply"]
            tags.append(.pubkey(replyPubkey, otherParameters: [TagMarker.reply.rawValue]))
        }
        let replyContent = PostReplyContent(content: content, mediaList: [])
        guard let contentJsonStr = replyContent.toJsonString() else {
            throw MomentsEventBuilderError.replyEncodingFailed
        }
        let event = try NostrEvent(kind: .momentsReply, content: contentJsonStr, tags: tags, signedBy: keyPair)
        return event
    }
}
