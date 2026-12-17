//
//  ChatManager.swift
//  MOSS
//

import MossClientDB
import Foundation
import MossKit
import MossNostrKit

extension SettingsEntityName {
    /// Whether the current user shows all pinned conversations
    static var userShowSticky = registerName("userShowSticky")
}

class ChatManager {
    weak var vc: ChatRootViewController?

    let keyPair: KeyPair
    let chatOperator: ChatOperator

    let queue = DispatchQueue(label: "com.moss.ChatManager", qos: .default)
    let lastMsgState = LastMsgState()
    private lazy var refreshChatListThrottler = Throttler(interval: 0.5, queue: queue)
    private lazy var sortAndReloadChatDataThrottler = Throttler(interval: 0.5, queue: queue)
    private lazy var updateUnreadCountThrottler = Throttler(interval: 0.5, queue: queue)

    init(keyPair: KeyPair) {
        self.keyPair = keyPair
        self.chatOperator = ChatOperator(keyPair: keyPair)
        refreshChatList()
        addObserver()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    var stickyChatData: [ChatModel] = []
    var chatData: [ChatModel] = []
    var showSticky: Bool {
        let _sticky: Bool? = SettingsOpr.shared.findByName(name: .userShowSticky)
        if let _sticky {
            return _sticky
        }
        return true
    }

    // MARK: - Refresh

    private var firstRefresh = true
    func refreshChatList() {
        queue.async { [weak self] in
            guard let self else { return }
            if self.firstRefresh {
                self.firstRefresh = false
                ChatDLog("First refresh chat list, no need to throttle")
                self._refreshChatList()
            } else {
                // Throttle the refresh to avoid too frequent updates
                self.refreshChatListThrottler.throttle { [weak self] in
                    ChatDLog("Throttled refresh chat list")
                    self?._refreshChatList()
                }
            }
        }
    }

    func sortAndReloadChatData() {
        queue.async { [weak self] in
            guard let self else { return }
            // Throttle the sorting and reloading to avoid too frequent updates
            self.sortAndReloadChatDataThrottler.throttle { [weak self] in
                ChatDLog("Throttled sort and reload chat data")
                self?._sortAndReloadChatData()
            }
        }
    }

    func updateUnreadCount(count: Int? = nil) {
        if let count {
            postUnreadNotification(count: count)
            return
        }
        queue.async { [weak self] in
            guard let self else { return }
            self.updateUnreadCountThrottler.throttle { [weak self] in
                self?.calculateUnreadCount()
            }
        }
    }

    // MARK: - Private

    private func calculateUnreadCount() {
        var unreadCount = 0
        stickyChatData.forEach { model in
            if !model.hideBadgeCount {
                unreadCount += model.badgeCount
            }
        }
        chatData.forEach { model in
            if !model.hideBadgeCount {
                unreadCount += model.badgeCount
            }
        }
        postUnreadNotification(count: unreadCount)
    }

    private func postUnreadNotification(count: Int) {
        let userInfo = ["unread_count": count]
        NotificationCenter.default.post(name: .chatUnreadDidUpdated, object: nil, userInfo: userInfo)
    }

    private func _refreshChatList() {
        if userDatabaseHelper.database == nil {
            // After switching accounts the database may not exist; return to avoid a crash
            return
        }
        let list = ChatOpr.shared.list()
        let summaryChatIds = list.map(\.id)
        let messageSummaries = MessageOpr.shared.getChatListMessageSummaries(
            chatIds: summaryChatIds
        )
        syncBARRefreshTimes(summaries: messageSummaries)

        var _stickyChatData: [ChatModel] = []
        var _chatData: [ChatModel] = []
        var _unreadCount = 0
        list.forEach { entity in
            let model = ChatModel(entity: entity)
            if let summary = messageSummaries[entity.id] {
                model.applyChatListMessageSummary(summary)
            }
            applyCachedLastMsgIfAvailable(to: model)
            scheduleChannelUnreadFallbackCleanupIfNeeded(for: model)
            if !model.hideBadgeCount {
                _unreadCount += model.badgeCount
            }
            if model.isSticky {
                _stickyChatData.append(model)
            } else {
                _chatData.append(model)
            }
        }

        reloadChatData(chatData: _chatData, stickyChatData: _stickyChatData)
        updateUnreadCount(count: _unreadCount)
    }

    private func scheduleChannelUnreadFallbackCleanupIfNeeded(for model: ChatModel) {
        guard model.chatType == .channel, model.channelUnreadCount > 0 else {
            return
        }
        channelService?.scheduleUnreadFallbackCleanup(
            chatId: model.chatID,
            chatUnreadCount: model.channelUnreadCount,
            messageUnreadCount: model.messageUnreadCount
        )
    }

    private func _sortAndReloadChatData() {
        reloadChatData(chatData: chatData, stickyChatData: stickyChatData)
    }

    private func reloadChatData(chatData: [ChatModel], stickyChatData: [ChatModel]) {
        // sort
        self.chatData = chatData.sorted { model1, model2 in
            return model1.chatTime > model2.chatTime
        }
        self.chatData.last?.isSectionLast = true
        self.stickyChatData = stickyChatData.sorted(by: { model1, model2 in
            return model1.chatTime > model2.chatTime
        })
        self.stickyChatData.last?.isSectionLast = true
        preloadFirstScreenLastMsgs()
        ChatILog("Reload chat list data, sticky count: \(self.stickyChatData.count), normal count: \(self.chatData.count)")
        // reload UI
        DispatchQueue.asyncMain { [weak self] in
            self?.vc?.reloadData()
        }
        syncChannelNotificationUnreadCounts(models: self.chatData + self.stickyChatData)
    }

    // MARK: - Extension Sync

    private func syncChannelNotificationUnreadCounts(models: [ChatModel]) {
        var unreadCounts: [String: Int] = [:]
        models.forEach { model in
            guard model.chatType == .channel else {
                return
            }
            unreadCounts[model.chatID] = model.badgeCount
        }
        extensionService.setChatNotificationUnreadCounts(unreadCounts)
    }

    func syncChannelNotificationUnreadCount(model: ChatModel) {
        guard model.chatType == .channel else {
            return
        }
        extensionService.setChatNotificationUnreadCount(
            chatId: model.chatID,
            count: model.badgeCount
        )
    }
}
