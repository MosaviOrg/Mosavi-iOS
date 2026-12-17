//
//  ChatService+Group.swift
//  MOSS
//

import Foundation
import MossKit
import MossNostrKit

extension ChatService {

    func pushGroupApply(config: PushGroupApplyConfiguration) {
        let vcConfig = GroupApplyViewController.Configuration(
            groupId: config.groupId,
            avatarURL: config.avatarURL,
            name: config.groupName,
            createdAt: config.createdAt,
            sharePubkey: config.sharePubkey,
            version: config.version,
            sig: config.sig
        )
        let applyVC = GroupApplyViewController(config: vcConfig)
        topNavigationController?.pushViewController(
            applyVC,
            animated: true,
            completion: { config.completion?(true) }
        )
    }

    func presentGroupCallMember(config: PresentGroupCallMemberConfiguration) {
        let memberVC = GroupCallMemberViewController(config: config)
        let groupNav = ChatBaseNavigationController(rootViewController: memberVC)
        config.fromVC?.present(groupNav, animated: true)
    }

    func runGroupHistoryTask(keyPair: KeyPair) async throws {
        try await runGroupHelperTask(keyPair: keyPair)
    }

    func runGroupAwakenTask() async throws {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return
        }
        try await runGroupHelperTask(keyPair: keyPair)
    }

    func runGroupUpgradeTask(keyPair: KeyPair) async throws {
        try await runGroupHelperUpgradeTask(keyPair: keyPair)
    }

    var groupNotificationBadgeCount: Int {
        return groupService?.dbCoordinator.notificationInfo?.unreadCount ?? 0
    }

    func enterGroupNotificationPage() {
        let groupNotificationVC = GroupNotificationListViewController()
        topNavigationController?.pushViewController(groupNotificationVC, animated: true)
    }

    // MARK: - Helper

    func runGroupHelperTask(keyPair: KeyPair) async throws {
        let groupManager = GroupHelperTaskManager(userKeyPair: keyPair)
        await groupManager.syncGroupData()
    }

    /// Upgrades a legacy group to a new group
    func runGroupHelperUpgradeTask(keyPair: KeyPair) async throws {
        let upgradeTask = GroupHelperUpgradeTask(userKeyPair: keyPair)
        try await upgradeTask.execute()
    }
}
