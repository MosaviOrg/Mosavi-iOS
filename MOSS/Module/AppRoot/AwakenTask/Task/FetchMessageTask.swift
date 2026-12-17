//
//  FetchMessageTask.swift
//  MOSS
//

import MossClientDB
import MossClientCore
import MossClientRelay
import Foundation
import MossNostrKit

extension SettingsEntityName {
    /// Dense message fetch cursor shared by Awaken and history message tasks.
    static var sinceOfDenseFetchMessage = registerName("sinceOfDenseFetchMessage")
}

class FetchMessageTask: AwakenTaskProtocol {
    var name: AwakenTaskName = .FetchMessageTask

    private let keyPair: KeyPair
    private var messageOpr: MessageOpr {
        MessageOpr.shared
    }
    private var settingsOpr: SettingsOpr {
        SettingsOpr.shared
    }

    private var until: Int {
        return AwakenTasksManager.now
    }

    required init(keyPair: KeyPair) {
        self.keyPair = keyPair
    }

    func shouldSkip() -> Bool {
        if FetchHistoryMessageManager.taskStatus() == .pending {
            // If HistoryMessageTask has not finished, skip FetchMessageTask
            // to avoid running both together, which would open too many relay connections
            MSLogger.info("AwakenTasksManager execTasks skip FetchMessageTask, because HistoryMessageTask is pending", category: .relay)
            return true
        }
        return false
    }

    func runTask() async -> Any? {
        let _chats = ChatOpr.shared.listAll()
        var chats = groupFilter(_chats)
        chats = messageChatFilter(chats)
        let sinceOfDenseFetchMessage: Int? = settingsOpr.findByName(name: .sinceOfDenseFetchMessage)
        let since = sinceOfDenseFetchMessage ?? 0

        let fetcher = DenseFetchMessage(keyPair: keyPair, list: chats, since: since + 1, until: until, limit: 100, eoseTimeout: 10.0)
        do {
            var maxCreatedAt: Int64?
            try await fetcher.execFetch { [weak self] data in
                // handle data
                guard let self else { return }
                for (chatId, messages) in data {
                    #if !DEBUG
                        MSLogger.info("FetchMessageTask fetch chatId: \(chatId), messages count: \(messages.count)")
                    #endif
                    try self.handleData(messages: messages)
                    // Use the newest message time as since
                    if let maxMsg = messages.first, maxMsg.createdAt > (maxCreatedAt ?? 0) {
                        maxCreatedAt = maxMsg.createdAt
                    }
                }
            }
            // After all data is processed, update the newest message time
            if let max = maxCreatedAt {
                try? self.settingsOpr.upsertSince(name: .sinceOfDenseFetchMessage, value: Int(max))
            }
        } catch {
            MSLogger.error("FetchMessageTask error: \(error)")
        }
        return nil
    }

    func handleData(messages: [MessageEvent]) throws {
        try Task.checkCancellation()

        let marker = MarkDenseFetchFlag()
        let markResult = marker.markFetchFlag(messages: messages)

        var newMessages: [MessageEventHandler.ProcessMessage] = []
        let messageEventHandler = MessageEventHandler(keyPair: keyPair)

        for (event, extra) in markResult {
            if let result = try? messageEventHandler.processMessageEvent(event: event, extra: extra, from: .newestTask) {
                newMessages.append(result)
            } else {
                MSLogger.error(
                    "FetchMessageTask handleData failed eventId: \(event.id), kind: \(event.kind.rawValue)"
                )
            }
        }
        #if !DEBUG
            MSLogger.info("FetchMessageTask handleData newMessages count: \(newMessages.count)")
            for msg in newMessages {
                MSLogger.info(
                    "FetchMessageTask handled event id: \(msg.event.id), kind: \(msg.event.kind.rawValue), createdAt: \(msg.event.createdAt)"
                )
            }
        #endif
        if newMessages.count > 0 {
            // Insert into the database
            let msgEntities = messageOpr.insertMany(data: newMessages.map { ($0.event, $0.plaintext, $0.extra) })
            // Notify
            NotificationCenter.default.post(name: .NewMessageDidReceived, object: Array(msgEntities.reversed()))
            NotificationCenter.default.post(name: .ChatDidUpserted, object: nil)
        }
    }

    /// Filters out group chats that have been left
    /// Messages are not fetched for group chats that have been left
    private func groupFilter(_ chats: [ChatEntity]) -> [ChatEntity] {
        let IGNORE_TIMES = Int64(60 * 60 * 24 * 7)  // 7 days
        let now = Int64(Date().currentTimestamp)
        var newChats: [ChatEntity] = []
        for chat in chats {
            if chat.type == .group {
                // Check whether I am a group member
                if GroupMemberOpr.shared.findSelf(groupId: chat.id) != nil {
                    // If I am a member, fetch history messages
                    newChats.append(chat)
                } else if let metadata = GroupMetadataOpr.shared.find(id: chat.id), let leaveTime = metadata.createdAt, leaveTime + IGNORE_TIMES < now {
                    // 1. The member is offline
                    // 2. The group owner removes the member from the group
                    // 3. When the member comes online, NewestEventTask runs first and fetches the metadata
                    // 4. At that point the member list no longer contains this member
                    // If this group's messages are not fetched, history messages such as "you were removed from the group" would be lost

                    // If already left, look up the leave time, i.e. the metadata update time
                    // If left within x days, fetch history messages
                    newChats.append(chat)
                }
            } else {
                newChats.append(chat)
            }
        }
        return newChats
    }

    /// The message fetch task only handles DM and group chat messages
    private func messageChatFilter(_ chats: [ChatEntity]) -> [ChatEntity] {
        return chats.filter { chat in
            switch chat.type {
            case .dm, .group:
                return true
            case .channel, .team:
                return false
            }
        }
    }
}
