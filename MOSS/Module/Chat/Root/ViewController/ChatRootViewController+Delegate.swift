//
//  ChatRootViewController+Delegate.swift
//  MOSS
//

import MossClientDB
import Foundation

extension ChatRootViewController: ChatTabTableViewDelegate {

    func didSelectedSearch() {
        SearchServiceInstance()?.pushSearchAllPage()
    }

    func didSelectedSticky(isSticky: Bool) {
        try? SettingsOpr.shared.upsert(name: .userShowSticky, value: isSticky)
    }

    func didSelectedChat(chat: ChatModel) {
        ChatILog("ChatRoot didSelectedChat chat: \(chat.chatID) type: \(chat.chatType)")
        switch chat.chatType {
        case .dm, .group, .channel, .team:
            let config = PushMessageConfiguration(chatId: chat.chatID)
            ChatServiceInstance()?.pushChatMessage(config: config)
        }
    }

    func didSelectedRead(chat: ChatModel) {
        ChatILog("ChatRoot didSelectedRead chat: \(chat.chatID) badgeCount: \(chat.badgeCount)")
        let chatId = chat.chatID
        let shouldClearChannelNotification = chat.chatType == .channel && chat.badgeCount > 0
        manager?.chatOperator.read(id: chatId, badgeCount: chat.badgeCount)
        if shouldClearChannelNotification {
            extensionService.resetChatNotificationState(chatId: chatId)
            Task {
                await extensionService.removeDeliveredNotifications(chatId: chatId)
            }
        }
    }

    func didSelectedHide(chat: ChatModel) {
        ChatILog("ChatRoot didSelectedHide chat: \(chat.chatID)")
        manager?.chatOperator.hide(id: chat.chatID)
    }

    func didSelectedDelete(chat: ChatModel) {
        ChatILog("ChatRoot didSelectedDelete chat: \(chat.chatID)")
        manager?.chatOperator.delete(id: chat.chatID, chatType: chat.chatType)
    }
}

extension ChatRootViewController: ChatHistoryMessageLoadViewDelegate {
    func didRetry() {
        retryAction()
    }

    func didCloseFailedView() {
        closeFailedView()
    }
}
