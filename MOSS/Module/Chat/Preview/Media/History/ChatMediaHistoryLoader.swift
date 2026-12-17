//
//  ChatMediaHistoryLoader.swift
//  MOSS
//

import Foundation
import MossClientDB

/// Manages data snapshots, loading strategy, cursors, state and deduplication for chat images and videos.
final class ChatMediaHistoryLoader {
    enum LoadStrategy {
        /// Pages by a fixed count; suited to on-demand loading in the horizontal media preview.
        case page(limit: Int)
        /// Fills one time group at a time in the given direction, so the existing grid in the media list is not rearranged.
        case section
    }

    let chatID: String
    let chatType: ChatType
    private let loadStrategy: LoadStrategy
    let deletedMsgAt: Int64
    private let queue = DispatchQueue(label: "com.moss.chat-media-history-loader")

    private(set) var mediaData: [MessageModel]
    var isLoading: Bool {
        return isLoadingOlder || isLoadingNewer
    }
    private(set) var isLoadingOlder = false
    private(set) var isLoadingNewer = false
    private(set) var reachedOldest: Bool
    private(set) var reachedNewest: Bool
    /// The older direction uses an upper-bound cursor and the newer direction a lower-bound cursor; query bounds include that second, and results are deduplicated by message ID.
    private var nextUntil: Int64?
    private var nextSince: Int64?
    /// Holds duplicate requests received while loading; once the current query finishes they are all called back with the same result.
    private var pendingOlderCompletions: [([MessageModel]) -> Void] = []
    private var pendingNewerCompletions: [([MessageModel]) -> Void] = []

    /// `initialMessages` is the chat message list's current snapshot in reverse chronological order.
    /// The Loader converts it to oldest-to-newest so Preview can display by index and keep the swipe-left-for-older-media interaction.
    init(
        chatID: String,
        chatType: ChatType,
        initialMessages: [MessageModel] = [],
        loadStrategy: LoadStrategy = .page(limit: 60),
        allowsPagination: Bool = true
    ) {
        self.chatID = chatID
        self.chatType = chatType
        self.loadStrategy = loadStrategy
        self.deletedMsgAt = ChatOpr.shared.find(id: chatID)?.deletedMsgAt ?? 0
        let mediaData = Array(
            initialMessages
                .filter { $0.deletedAt == 0 && Self.isMediaModel($0) }
                .reversed()
        )
        self.mediaData = mediaData
        self.nextUntil = mediaData.first.map { Int64($0.date.timeIntervalSince1970) }
        self.nextSince = mediaData.last.map { Int64($0.date.timeIntervalSince1970) }
        self.reachedOldest = !allowsPagination
        // An empty snapshot loads from the newest end of the database backwards; for a non-empty snapshot the loading strategy alone cannot tell whether the newest end has been reached.
        self.reachedNewest = !allowsPagination || mediaData.isEmpty
    }

    /// Builds a single-item media snapshot without further paging, for preview scenarios such as quoted messages.
    convenience init(snapshot model: MessageModel) {
        self.init(
            chatID: model.chatID,
            chatType: model.chatType,
            initialMessages: [model],
            allowsPagination: false
        )
    }

    /// Loads older media using the strategy chosen at init and inserts the result at the head of `mediaData`.
    func loadOlderMedia(completion: @escaping ([MessageModel]) -> Void) {
        if isLoadingOlder {
            pendingOlderCompletions.append(completion)
            return
        }
        guard !reachedOldest else {
            completion([])
            return
        }

        isLoadingOlder = true
        let until = nextUntil
        let existingIDs = Set(mediaData.map(\.messageID))
        let sectionStart = incompleteOldestSectionStart(until: until)
        queue.async { [self] in
            let result: LoadResult
            switch loadStrategy {
            case let .page(limit):
                result = loadOlderPage(limit: limit, until: until, excluding: existingIDs)
            case .section:
                result = loadOlderSection(
                    until: until,
                    initialSectionStart: sectionStart,
                    excluding: existingIDs
                )
            }
            DispatchQueue.main.async { [self] in
                isLoadingOlder = false
                nextUntil = result.nextCursor
                reachedOldest = result.reachedBoundary
                // The two directions may query concurrently; deduplicate again before committing so the boundary second is not merged by both sides.
                let models = modelsNotAlreadyLoaded(result.models)
                mediaData.insert(contentsOf: models, at: 0)

                let completions = [completion] + pendingOlderCompletions
                pendingOlderCompletions.removeAll()
                completions.forEach { $0(models) }
            }
        }
    }

    /// Loads newer media using the strategy chosen at init and appends the result to the tail of `mediaData`.
    func loadNewerMedia(completion: @escaping ([MessageModel]) -> Void) {
        if isLoadingNewer {
            pendingNewerCompletions.append(completion)
            return
        }
        guard !reachedNewest else {
            completion([])
            return
        }

        isLoadingNewer = true
        let since = nextSince
        let existingIDs = Set(mediaData.map(\.messageID))
        queue.async { [self] in
            let result: LoadResult
            switch loadStrategy {
            case let .page(limit):
                result = loadNewerPage(limit: limit, since: since, excluding: existingIDs)
            case .section:
                result = loadNewerSection(since: since, excluding: existingIDs)
            }
            DispatchQueue.main.async { [self] in
                isLoadingNewer = false
                nextSince = result.nextCursor
                reachedNewest = result.reachedBoundary
                let models = modelsNotAlreadyLoaded(result.models)
                mediaData.append(contentsOf: models)

                let completions = [completion] + pendingNewerCompletions
                pendingNewerCompletions.removeAll()
                completions.forEach { $0(models) }
            }
        }
    }
}

private extension ChatMediaHistoryLoader {
    func incompleteOldestSectionStart(until: Int64?) -> Int64? {
        guard let oldestDate = mediaData.first?.date else { return nil }
        let sectionStart = sectionStartTimestamp(for: oldestDate)
        guard until.map({ $0 >= sectionStart }) ?? true else { return nil }
        return sectionStart
    }

    func modelsNotAlreadyLoaded(_ models: [MessageModel]) -> [MessageModel] {
        let loadedIDs = Set(mediaData.map(\.messageID))
        return models.filter { !loadedIDs.contains($0.messageID) }
    }

    static func isMediaModel(_ model: MessageModel) -> Bool {
        let semanticType = model.messageType.semanticType
        return semanticType == .image || semanticType == .video
    }
}
