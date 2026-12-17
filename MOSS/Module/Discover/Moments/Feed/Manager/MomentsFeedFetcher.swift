//
//  MomentsPostListFetcher.swift
//  MOSS
//

import MossClientNet

import MossClientDB
import MossNostrKit

class MomentsPostListFetcher {
    private let lock = NSLock()
    var loading: Bool = false

    /// Set the source
    let keyPair: KeyPair
    let source: MomentsPostSource
    let apiService: MossApiService
    var limit: Int = 20

    var postOpr: PostOpr {
        return PostOpr.shared
    }

    init(keyPair: KeyPair, source: MomentsPostSource) {
        self.keyPair = keyPair
        self.source = source
        self.apiService = MossApiService(keyPair: keyPair)
    }

    /// Fetch cached data from the database
    func findCacheData() async -> [PostEntity] {
        let data = postOpr.find(source: source)
        return data
    }

    func refresh() async throws -> [PostEntity] {
        let data: [PostEntity]
        switch source {
        case .square:
            data = try await refreshSquare()
        case .user:
            data = try await refreshUserPosts()
        }

        return data
    }

    func loadMore(lastPostID cursor: String) async throws -> [PostEntity] {
        let data: [PostEntity]
        switch source {
        case .square:
            data = try await loadMoreSquare(cursor: cursor)
        case .user:
            data = try await loadMoreUserPosts(cursor: cursor)
        }

        return data
    }

    internal func checkLoading() -> Bool {
        lock.lock()
        defer {
            lock.unlock()
        }
        if loading {
            return true
        } else {
            loading = true
            return false
        }
    }

    internal func refreshSquare() async throws -> [PostEntity] {
        let data = try await apiService.squarePostList(limit: limit)
        let postList = data.postList
        let entities = postList.map { $0.transformToPostEntity() }
        // only insert if refreshing
        try? postOpr.insert(entities, source: source)
        return entities
    }

    internal func loadMoreSquare(cursor: String) async throws -> [PostEntity] {
        let data = try await apiService.squarePostList(cursor: cursor, direction: .next, limit: limit)
        let postList = data.postList
        let entities = postList.map { $0.transformToPostEntity() }
        return entities
    }

    internal func refreshUserPosts() async throws -> [PostEntity] {
        let userPubkey = source.rawValue

        let data = try await apiService.userPostList(pubkey: userPubkey, direction: .refresh, limit: limit)
        let postList = data.postList
        let entities = postList.map { $0.transformToPostEntity() }
        // only insert if refreshing
        try? postOpr.insert(entities, source: source)
        return entities
    }

    internal func loadMoreUserPosts(cursor: String) async throws -> [PostEntity] {
        let userPubkey = source.rawValue

        let data = try await apiService.userPostList(pubkey: userPubkey, cursor: cursor, direction: .next, limit: limit)
        let postList = data.postList
        let entities = postList.map { $0.transformToPostEntity() }
        return entities
    }
}
