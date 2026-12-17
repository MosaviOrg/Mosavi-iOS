//
//  ChatMediaHistoryLoader+Query.swift
//  MOSS
//

import Foundation
import MossClientDB

// DB queries only return media and the next-page cursor; load state, snapshot merging and callbacks are still managed by the main file.
extension ChatMediaHistoryLoader {
    struct LoadResult {
        let models: [MessageModel]
        /// Time cursor for the next query in the same direction.
        let nextCursor: Int64?
        /// Whether the data boundary in the current query direction has been reached.
        let reachedBoundary: Bool
    }

    func loadOlderPage(
        limit: Int,
        until: Int64?,
        excluding existingIDs: Set<String>
    ) -> LoadResult {
        var currentUntil = until

        while true {
            let entities = MessageOpr.shared.listMediaWith(
                chatId: chatID,
                limit: limit,
                until: currentUntil,
                deletedMsgAt: deletedMsgAt
            )
            let nextUntil = entities.last.map { $0.createdAt - 1 }
            let reachedOldest = entities.count < limit || nextUntil == nil
            let models = makeModels(from: entities, excluding: existingIDs)
            if !models.isEmpty || reachedOldest {
                return .init(
                    models: models,
                    nextCursor: nextUntil,
                    reachedBoundary: reachedOldest
                )
            }
            currentUntil = nextUntil
        }
    }

    func loadNewerPage(
        limit: Int,
        since: Int64?,
        excluding existingIDs: Set<String>
    ) -> LoadResult {
        guard var currentSince = since else {
            return .init(models: [], nextCursor: nil, reachedBoundary: true)
        }

        while true {
            let entities = MessageOpr.shared.listMediaWith(
                chatId: chatID,
                limit: limit,
                since: currentSince,
                deletedMsgAt: deletedMsgAt
            )
            let nextSince = entities.last.map { $0.createdAt + 1 }
            let reachedNewest = entities.count < limit || nextSince == nil
            let models = makeModels(
                from: entities,
                excluding: existingIDs,
                reversesDatabaseOrder: false
            )
            if !models.isEmpty || reachedNewest {
                return .init(
                    models: models,
                    nextCursor: nextSince,
                    reachedBoundary: reachedNewest
                )
            }
            currentSince = nextSince ?? currentSince
        }
    }

    func loadOlderSection(
        until: Int64?,
        initialSectionStart: Int64?,
        excluding existingIDs: Set<String>
    ) -> LoadResult {
        var currentUntil = until
        var sectionStart = initialSectionStart

        while true {
            if let lowerBound = sectionStart {
                let entities = MessageOpr.shared.listMediaWith(
                    chatId: chatID,
                    since: lowerBound,
                    until: currentUntil,
                    deletedMsgAt: deletedMsgAt
                )
                let nextUntil = lowerBound - 1
                let reachedOldest = nextUntil <= deletedMsgAt
                let models = makeModels(from: entities, excluding: existingIDs)
                if !models.isEmpty || reachedOldest {
                    return .init(
                        models: models,
                        nextCursor: nextUntil,
                        reachedBoundary: reachedOldest
                    )
                }

                // The current section is already complete; continue to find and fill the next earlier section.
                currentUntil = nextUntil
                sectionStart = nil
                continue
            }

            // First fetch the media closest to the cursor to determine the next section, then query that section fully by its time range.
            let boundaryEntities = MessageOpr.shared.listMediaWith(
                chatId: chatID,
                limit: 1,
                until: currentUntil,
                deletedMsgAt: deletedMsgAt
            )
            guard let boundaryCreatedAt = boundaryEntities.last?.createdAt else {
                return .init(
                    models: [],
                    nextCursor: nil,
                    reachedBoundary: true
                )
            }

            let boundaryModels = makeModels(from: boundaryEntities, excluding: existingIDs)
            guard let oldestModel = boundaryModels.first else {
                currentUntil = boundaryCreatedAt - 1
                continue
            }
            sectionStart = sectionStartTimestamp(for: oldestModel.date)
        }
    }

    func loadNewerSection(since: Int64?, excluding existingIDs: Set<String>) -> LoadResult {
        guard var currentSince = since else {
            return .init(models: [], nextCursor: nil, reachedBoundary: true)
        }

        // A search jump yields a mid-history snapshot. Starting from the snapshot's newest message, query complete time groups one by one going forward;
        // empty groups are skipped until media is found or the current time is reached.
        let now = Date()
        let newestTimestamp = Int64(now.timeIntervalSince1970)
        while currentSince <= newestTimestamp {
            let sectionEnd = min(
                sectionEndTimestamp(
                    for: Date(timeIntervalSince1970: TimeInterval(currentSince)),
                    relativeTo: now
                ),
                newestTimestamp
            )
            let entities = MessageOpr.shared.listMediaWith(
                chatId: chatID,
                since: currentSince,
                until: sectionEnd,
                deletedMsgAt: deletedMsgAt
            )
            let nextSince = sectionEnd + 1
            let reachedNewest = nextSince > newestTimestamp
            let models = makeModels(from: entities, excluding: existingIDs)
            if !models.isEmpty || reachedNewest {
                return .init(
                    models: models,
                    nextCursor: reachedNewest ? nil : nextSince,
                    reachedBoundary: reachedNewest
                )
            }
            currentSince = nextSince
        }
        return .init(models: [], nextCursor: nil, reachedBoundary: true)
    }

    func sectionStartTimestamp(for date: Date) -> Int64 {
        return Int64(ChatMediaSectionPeriod.resolve(for: date).startDate.timeIntervalSince1970)
    }

    private func sectionEndTimestamp(for date: Date, relativeTo now: Date) -> Int64 {
        return Int64(
            ChatMediaSectionPeriod.resolve(for: date, relativeTo: now).endDate.timeIntervalSince1970
        )
    }

    private func makeModels(
        from entities: [MessageEntity],
        excluding existingIDs: Set<String>,
        reversesDatabaseOrder: Bool = true
    ) -> [MessageModel] {
        let models = entities.compactMap { entity -> MessageModel? in
            guard entity.deletedAt == 0 else {
                return nil
            }
            let semanticType = entity.modelType.semanticType
            guard semanticType == .image || semanticType == .video else {
                return nil
            }
            let model = entity.transformModel(chatId: chatID, chatType: chatType)
            return existingIDs.contains(model.messageID) ? nil : model
        }
        // The Loader is oldest to newest externally; DB results for the older direction and section queries need to be reversed.
        return reversesDatabaseOrder ? Array(models.reversed()) : models
    }
}
