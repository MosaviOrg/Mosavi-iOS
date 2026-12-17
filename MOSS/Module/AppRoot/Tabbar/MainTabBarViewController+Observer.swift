//
//  MainTabBarViewController+Observer.swift
//  MOSS
//

import MossKit

extension MainTabBarViewController {

    func addObserver() {
        addAppStatusObserver()
        NotificationCenter.default.addObserver(self, selector: #selector(appLanguageDidChanged), name: AppLanguageDidChangedNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(chatUnreadDidUpdated(_:)), name: .chatUnreadDidUpdated, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(contactDidUpdated(_:)), name: .newFriendsDidUpdated, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(contactDidUpdated(_:)), name: .groupNotificationDidChanged, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(contactDidUpdated(_:)), name: .channelNotificationDidChanged, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(momentsDataDidUpdate(_:)), name: .momentsInteractionDidUpdate, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(momentsDataDidUpdate(_:)), name: .momentsNewPostDidUpdate, object: nil)
    }

    @objc private func appLanguageDidChanged() {
        if let keyPair = AccountServiceInstance()?.keyPair {
            PushService.upsertTokens(keyPair: keyPair)
        }
        DispatchQueue.asyncMain { [weak self] in
            guard let self else { return }
            updateUI()
            updateTabsBadgesDelay()
        }
    }

    @objc private func chatUnreadDidUpdated(_ notification: Notification) {
        guard let unreadCount = notification.userInfo?["unread_count"] as? Int else {
            return
        }
        DispatchQueue.asyncMain { [weak self] in
            guard let self else { return }
            chatUnreadCount = unreadCount
            updateChatTabBadge()
            updateAppBadgeCount()
        }
    }

    @objc private func contactDidUpdated(_ notification: Notification) {
        DispatchQueue.asyncMain { [weak self] in
            guard let self else { return }
            updateContactTabBadge()
        }
    }

    @objc private func momentsDataDidUpdate(_ notification: Notification) {
        DispatchQueue.asyncMain { [weak self] in
            guard let self else { return }
            updateDiscoverTabBadge()
        }
    }
}
