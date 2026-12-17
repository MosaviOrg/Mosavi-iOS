//
//  ChatManager+Observer.swift
//  MOSS
//

import Foundation

extension ChatManager {

    internal func addObserver() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(userMetadataEntityDidUpdate(_:)),
            name: .UserMetadataEntityDidUpserted,
            object: nil)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(chatMetadataEntityDidUpdate(_:)),
            name: .GroupMetadataEntityDidUpserted,
            object: nil)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(chatMetadataEntityDidUpdate(_:)),
            name: .ChannelMetadataEntityDidUpserted,
            object: nil)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(chatDidUpserted(_:)),
            name: .ChatDidUpserted,
            object: nil)
        // Contact relation updated, such as block delete
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(refreshChatList(with:)),
            name: .ContactRelationShipDidUpserted,
            object: nil)
        // Group call updated, such as call start or end
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(refreshChatList(with:)),
            name: .GroupCallDidUpdated,
            object: nil)
        // App language changed, refresh chat(eg. team chat)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(refreshChatList(with:)),
            name: AppLanguageDidChangedNotification,
            object: nil)
    }

    @objc private func userMetadataEntityDidUpdate(_ notification: Notification) {
        guard let pubkey = notification.object as? String else {
            return
        }
        refreshCells(lastMessagePubkey: pubkey)
    }

    @objc private func chatMetadataEntityDidUpdate(_ notification: Notification) {
        guard let id = notification.object as? String else {
            return
        }
        refreshCell(chatId: id)
    }

    @objc private func chatDidUpserted(_ notification: Notification) {
        if let chatId = notification.object as? String {
            if let userInfo = notification.userInfo {
                let isSticky = userInfo["isSticky"]
                let isHide = userInfo["isHide"]
                if isSticky != nil || isHide != nil {
                    // Clear the related cache when the list structure changes so a new model does not reuse stale lastMsg state.
                    clearLastMsgCache(chatId: chatId)
                    refreshChatList()
                } else {
                    refreshCell(chatId: chatId)
                    updateUnreadCount()
                    // Read time and unread count changes do not affect list ordering, so no reload is needed.
                    let shouldReload = userInfo["lastReadedAt"] == nil && userInfo["unreadCount"] == nil
                    if shouldReload {
                        sortAndReloadChatData()
                    }
                }
            } else {
                // When userInfo is empty the exact change is unknown; clear the cache and do a full refresh.
                clearLastMsgCache(chatId: chatId)
                refreshChatList()
            }
        } else {
            // insert or delete
            refreshChatList()
        }
    }

    @objc private func refreshChatList(with notification: Notification) {
        refreshChatList()
    }
}
