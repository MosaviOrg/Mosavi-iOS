//
//  ChatManager+LastMsg.swift
//  MOSS
//

import MossClientDB
import Foundation

extension ChatManager {
    // MARK: - State

    final class LastMsgState {
        fileprivate let cacheLimit = 200
        fileprivate var cache: [String: ChatModel.LastMsgSnapshot] = [:]
        fileprivate var cacheOrder: [String] = []
    }

    // MARK: - Refresh

    func refreshCell(chatId: String) {
        queue.async { [weak self] in
            guard let self else { return }
            let model = self.findModel(chatId: chatId)
            model?.updateModel()
            if let model {
                self.storeLastMsgCache(model: model)
                self.syncChannelNotificationUnreadCount(model: model)
            }
        }
    }

    func refreshCells(lastMessagePubkey pubkey: String) {
        queue.async { [weak self] in
            guard let self else { return }
            let models = (self.chatData + self.stickyChatData).filter { model in
                return model.lastMessage?.pubkey == pubkey
            }
            models.forEach { model in
                model.updateModel()
                self.storeLastMsgCache(model: model)
            }
        }
    }

    // MARK: - Loading

    func loadLastMsgIfNeeded(model: ChatModel) {
        queue.async { [weak self, weak model] in
            guard let self, let model, !model.isLastMsgLoaded else {
                return
            }
            if self.applyCachedLastMsgIfAvailable(to: model) {
                model.notifyDidUpdate()
                return
            }

            model.updateLastMsg()
            let snapshot = model.makeLastMsgSnapshot()
            self.storeLastMsgCache(snapshot, chatId: model.chatID)

            if let currentModel = self.findModel(chatId: model.chatID),
               currentModel !== model,
               currentModel.canApplyLastMsgSnapshot(snapshot) {
                currentModel.applyLastMsgSnapshot(snapshot)
                currentModel.notifyDidUpdate()
            } else {
                model.notifyDidUpdate()
            }
        }
    }

    func preloadFirstScreenLastMsgs() {
        let preloadCount = 10
        let models =
            Array(stickyChatData.prefix(preloadCount)) +
            Array(chatData.prefix(preloadCount))
        for model in models where !model.isLastMsgLoaded {
            model.updateLastMsg()
            storeLastMsgCache(model: model)
        }
    }

    // MARK: - BAR

    func syncBARRefreshTimes(summaries: [String: ChatListMessageSummary]) {
        summaries.forEach { chatId, summary in
            guard summary.lastMessageID != nil else {
                return
            }
            if let burnAt = summary.lastMessageBurnAt {
                BARService?.addRefreshTime(burnAt, for: chatId)
            } else {
                BARService?.clearRefreshTime(for: chatId)
            }
        }
    }

    // MARK: - Cache

    func clearLastMsgCache(chatId: String) {
        queue.async { [weak self] in
            self?.removeLastMsgCache(chatId: chatId)
        }
    }

    @discardableResult
    func applyCachedLastMsgIfAvailable(to model: ChatModel) -> Bool {
        guard let snapshot = lastMsgState.cache[model.chatID] else {
            return false
        }
        guard model.canApplyLastMsgSnapshot(snapshot) else {
            removeLastMsgCache(chatId: model.chatID)
            return false
        }
        lastMsgState.cacheOrder.removeAll { $0 == model.chatID }
        lastMsgState.cacheOrder.append(model.chatID)
        model.applyLastMsgSnapshot(snapshot)
        return true
    }

    // MARK: - Private

    private func findModel(chatId: String) -> ChatModel? {
        return chatData.first { $0.chatID == chatId } ??
            stickyChatData.first { $0.chatID == chatId }
    }

    private func storeLastMsgCache(model: ChatModel) {
        guard model.isLastMsgLoaded else {
            return
        }
        storeLastMsgCache(model.makeLastMsgSnapshot(), chatId: model.chatID)
    }

    private func storeLastMsgCache(_ snapshot: ChatModel.LastMsgSnapshot, chatId: String) {
        lastMsgState.cache[chatId] = snapshot
        lastMsgState.cacheOrder.removeAll { $0 == chatId }
        lastMsgState.cacheOrder.append(chatId)
        while lastMsgState.cacheOrder.count > lastMsgState.cacheLimit {
            let removedChatId = lastMsgState.cacheOrder.removeFirst()
            lastMsgState.cache.removeValue(forKey: removedChatId)
        }
    }

    private func removeLastMsgCache(chatId: String) {
        lastMsgState.cache.removeValue(forKey: chatId)
        lastMsgState.cacheOrder.removeAll { $0 == chatId }
    }
}
