//
//  MomentsSubscriber.swift
//  MOSS
//

import MossClientDB
import MossClientNet
import Combine
import Foundation
import MossKit
import MossNostrKit

extension SettingsEntityName {
    /// Time of the last visit to the interaction message list, 13-digit timestamp
    static var lastReadAtOfMomentsInteraction = registerName("lastReadAtOfMomentsInteraction")
}

class MomentsSubscriber {
    struct InteractionData {
        let lastActionPubkey: String
        let count: Int
    }

    struct MomentsSocketResponse: Decodable {
        let squareFeed: [MomentsInteractionData]?
    }

    /// Shared state in the subscriber that is updated by background queues and read by the UI thread.
    private struct State {
        /// Latest post.
        var newPost: MomentsPost?
        /// Unread interaction data.
        var interactionData: InteractionData?
    }

    internal let queue = DispatchQueue(label: "com.moss.momentsSubscriber")
    var cancellable: AnyCancellable?
    /// Lock for shared state access; ensures value-type copying and releasing old values never run concurrently.
    private let stateLock = NSLock()
    /// Subscription state protected by `stateLock`.
    private var state = State()

    /// New post notification.
    var newPost: MomentsPost? {
        get {
            withStateLock { state.newPost }
        }
        set {
            withStateLock { state.newPost = newValue }
        }
    }

    /// Interaction notification data.
    var interactionData: InteractionData? {
        get {
            withStateLock { state.interactionData }
        }
        set {
            withStateLock { state.interactionData = newValue }
        }
    }

    var myPubkey: String? {
        return keyPair?.publicKeyHex
    }

    var keyPair: KeyPair? {
        return AccountServiceInstance()?.keyPair
    }

    var pubkeyB: String? {
        return BotPubkeyCache.shared.getPubkey()
    }

    init() {
        initNewPost()
        initInteractionData()
        subscribe()
    }

    deinit {
        cancellable?.cancel()
    }

    private func subscribe() {
        cancellable = GatewayWebSocketPublisher.shared.momentsPublisher.compactMap { response -> MomentsSocketResponse? in
            if response.isEncrypted == false {
                let momentsData: MomentsSocketResponse? = try? response.parseData()
                MMDLog("MomentsSubscriber subscribe got unencrypted data: \(String(describing: momentsData))")
                return momentsData
            }
            // Decrypt
            if let keyPair = self.keyPair, let pubkeyB = self.pubkeyB {
                let momentsData: MomentsSocketResponse? = try? response.decryptData(privateKeyA: keyPair.privateKeyHex, publicKeyB: pubkeyB)
                MMDLog("MomentsSubscriber subscribe got encrypted data: \(String(describing: momentsData))")
                return momentsData
            }

            return nil
        }.receive(on: queue).sink { [weak self] data in
            guard let self else { return }
            data.squareFeed?.forEach { self.handleData($0) }
            self.upsertData(data.squareFeed ?? [])
        }
    }

    private func handleData(_ data: MomentsInteractionData) {
        switch data {
        case .post(let postID, let post):
            if post.deletedAt == nil {
                addPost(post: post)
            } else {
                removePost(postID: postID)
            }

        case .likes(let postID, _, let likes):
            if likes.deletedAt == nil {
                increaseInteractionData(postID: postID, likes: likes)
                addLikes(postID: postID, likes: likes)
            } else {
                removeLikes(postID: postID, likeID: likes.likeId)
            }

        case .reply(let postID, _, let reply):
            if reply.deletedAt == nil {
                increaseInteractionData(postID: postID, reply: reply)
                addReply(postID: postID, reply: reply)
            } else {
                removeReply(postID: postID, replyID: reply.replyId)
            }

        case .unknown:
            break
        }
    }

    private func withStateLock<T>(_ body: () throws -> T) rethrows -> T {
        stateLock.lock()
        defer { stateLock.unlock() }
        return try body()
    }
}
