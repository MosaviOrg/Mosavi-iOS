//
//  MomentsFeedManager.swift
//  MOSS
//

import MossClientDB
import MossNostrKit

struct MomentsFeedManagerConfig {
    let keyPair: KeyPair
    let source: MomentsPostSource
}

class MomentsFeedManager {
    private let queue = DispatchQueue(label: "com.moss.momentsFeedManager")

    let config: MomentsFeedManagerConfig
    let fetcher: MomentsPostListFetcher
    let postOperator: MomentsPostOperator

    weak var delegate: MomentsFeedManagerDelegate?

    /// List of posts being published locally
    var localPostList: [MomentsPostModel] = []
    /// List of posts delivered by the server
    var postList: [MomentsPostModel] = []

    var allPostList: [MomentsPostModel] {
        return localPostList + postList
    }

    var keyPair: KeyPair { config.keyPair }
    var source: MomentsPostSource { config.source }

    var isSelf: Bool {
        switch source {
        case .square:
            return true
        case .user(let pubkey):
            return pubkey == keyPair.publicKeyHex
        }
    }

    /// Interaction message data
    var interactionData: MomentsSubscriber.InteractionData? {
        momentsService?.subscriber?.interactionData
    }

    deinit {
        MMILog("MomentsFeedManager deinit")
        NotificationCenter.default.removeObserver(self)
    }

    init(config: MomentsFeedManagerConfig) {
        // Initialize with configuration
        self.config = config
        self.fetcher = MomentsPostListFetcher(keyPair: config.keyPair, source: config.source)
        self.postOperator = MomentsPostOperator(keyPair: config.keyPair)
        addObservers()
    }

    /// Rebuild the YYText rich text when switching dark mode
    func rebuildAttributedText() {
        localPostList.forEach { $0.rebuildAttributedText() }
        postList.forEach { $0.rebuildAttributedText() }
    }

    // MARK: - Data

    private(set) var initFinished = false
    /// Loads locally cached publish queue data and cached data
    func initList() async {
        if isSelf {
            await initLocalPostList()
        }
        await initDataUsingCache()
        initFinished = true
    }

    /// Requests the latest list data and refreshes
    /// - Returns: The list count after refresh; nil on failure
    func refreshList() async -> Int? {
        do {
            let entities = try await fetcher.refresh()
            let list = entities.map { MomentsPostModel(with: $0) }
            MMILog("MomentsFeedManager refreshList, list count: \(list.count)")
            safeSetPostList(list)

            if source == .square {
                // After the square list refreshes, clear the new-Moments marker
                momentsService?.subscriber?.updateNewPost(nil)
            }

            return list.count
        } catch {
            MMELog("MomentsFeedManager Failed to refresh moments list: \(error)")
            DispatchQueue.asyncMain {
                error.showApiErrorToast()
            }
            return nil
        }
    }

    /// Loads more history data
    /// - Returns: The number loaded this time; nil on failure, 0 if there is no more
    func loadMore() async -> Int? {
        if source == .square, postList.count >= AppSettings.Moments.maxNumberOfMomentsPost {
            // The square post list reached the maximum post count; cannot load more
            return 0
        }

        guard let lastPostID = postList.last?.postID else {
            MMELog("MomentsFeedManager No more posts to load")
            return nil
        }
        do {
            let entities = try await fetcher.loadMore(lastPostID: lastPostID)
            let list = entities.map { MomentsPostModel(with: $0) }
            MMILog("MomentsFeedManager loadMore, append list count: \(list.count)")
            safeAppendPostList(list)
            return list.count
        } catch {
            MMELog("MomentsFeedManager Failed to load more moments list: \(error)")
            DispatchQueue.asyncMain {
                error.showApiErrorToast()
            }
            return nil
        }
    }

    private func initDataUsingCache() async {
        let data = await fetcher.findCacheData()
        let list = data.map { MomentsPostModel(with: $0) }
        MMILog("MomentsFeedManager initDataUsingCache, list count: \(list.count)")
        safeSetPostList(list)
    }

    @discardableResult
    func deletePost(postID: String) -> Bool {
        var postList = postList
        let index = postList.firstIndex(where: { $0.postID == postID })
        if let index {
            MMILog("MomentsFeedManager deletePost index: \(index), postID: \(postID)")
            postList.remove(at: index)
            safeSetPostList(postList)
            return true
        } else {
            MMELog("MomentsFeedManager deletePost not found postID: \(postID)")
            return false
        }
    }

    // MARK: - Safe access

    private let lock = NSLock()

    func safeSetPostList(_ list: [MomentsPostModel]) {
        lock.lock()
        defer { lock.unlock() }
        self.postList = list
    }

    func safeAppendPostList(_ list: [MomentsPostModel]) {
        lock.lock()
        defer { lock.unlock() }
        self.postList.append(contentsOf: list)
    }

    func safeSetLocalPostList(_ list: [MomentsPostModel]) {
        lock.lock()
        defer { lock.unlock() }
        self.localPostList = list
    }
}
