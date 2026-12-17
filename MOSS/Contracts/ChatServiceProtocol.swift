//
//  ChatServiceProtocol.swift
//  MOSS
//

import MossClientDB
import Foundation
import MossKit
import MossNostrKit

extension Notification.Name {

    /// Chat unread message count did update
    /// - UserInfo key: unread_count
    static var chatUnreadDidUpdated = Notification.Name("chatUnreadDidUpdated")

    /// Group notification did change
    /// - UserInfo key: unread_count
    static var groupNotificationDidChanged = Notification.Name("groupNotificationDidChanged")

    /// Channel notification did change
    /// - UserInfo key: unread_count
    static var channelNotificationDidChanged = Notification.Name("channelNotificationDidChanged")
}

struct PushMessageConfiguration {
    let chatId: String
    let initMessageID: String?
    let initMessageCreatedAt: Int64?

    /// Allow Push multiple pages, Default is false
    var allowMultipleChatPages: Bool = false

    init(messageEntity: MessageEntity, allowMultipleChatPages: Bool = false) {
        self.init(chatId: messageEntity.chatId, initMessageID: messageEntity.id, initMessageCreatedAt: messageEntity.createdAt, allowMultipleChatPages: allowMultipleChatPages)
    }

    init(chatId: String,
         initMessageID: String? = nil,
         initMessageCreatedAt: Int64? = nil,
         allowMultipleChatPages: Bool = false) {
        self.chatId = chatId
        self.initMessageID = initMessageID
        self.initMessageCreatedAt = initMessageCreatedAt
        self.allowMultipleChatPages = allowMultipleChatPages
    }
}

struct PushGroupApplyConfiguration {
    typealias Completion = (Bool) -> Void

    let groupId: String
    let groupName: String?
    let avatarURL: URL?
    let createdAt: Int64
    let sharePubkey: String?
    let sig: String?
    let version: String?
    let completion: Completion?

    init(groupId: String,
         groupName: String?,
         avatarURL: URL?,
         createdAt: Int64,
         sharePubkey: String? = nil,
         sig: String? = nil,
         version: String?,
         completion: Completion? = nil) {
        self.groupId = groupId
        self.groupName = groupName
        self.avatarURL = avatarURL
        self.createdAt = createdAt
        self.sharePubkey = sharePubkey
        self.sig = sig
        self.version = version
        self.completion = completion
    }
}

struct PresentGroupCallMemberConfiguration {
    let groupId: String
    let callingPubkeys: [String]?
    let fromVC: UIViewController?

    let completion: (([String]) -> Void)?
}

protocol ChatServiceProtocol: MSServiceProtocol {

    /// configure key pair for chat service
    /// - Parameters:
    /// - old: Old account key pair, can be nil
    /// - new: New account key pair, can be nil
    func configService(old: KeyPair?, new: KeyPair?)

    /// Push chat message page
    /// - Parameter config: Use ```PushMessageConfiguration```
    func pushChatMessage(config: PushMessageConfiguration)

    /// Push chat detail page
    /// - Parameter chatId: DM is pubkey, group is groupId
    func pushChatDetail(chatId: String)

    func retryBurnAfterReadRequest() async

    func purgeExpiredBARMessages() async

    func purgeStaleUnreadBARMessages() async

    // MARK: - Group

    /// Push group apply page
    func pushGroupApply(config: PushGroupApplyConfiguration)

    /// Present group call member page
    func presentGroupCallMember(config: PresentGroupCallMemberConfiguration)

    /// Runs the group chat history fetch task; called on user login
    func runGroupHistoryTask(keyPair: KeyPair) async throws

    /// Runs the group chat wake-up fetch task; called on cold/warm launch after login
    func runGroupAwakenTask() async throws

    /// Legacy group to new group upgrade task; called on login and cold/warm launch; first on login, last on cold/warm launch
    func runGroupUpgradeTask(keyPair: KeyPair) async throws

    /// Unread count of group notifications
    var groupNotificationBadgeCount: Int { get }

    /// Opens the group notifications page
    func enterGroupNotificationPage()

    // MARK: - Channel

    /// Channel join entry:
    /// 1. If a local conversation exists, open the chat page directly
    /// 2. Otherwise fetch the channel info and open the join page
    func pushChannelApplyOrMessage(
        channelId: String,
        onSuccess: (() -> Void)?,
        onFailure: (() -> Void)?
    )

    /// Unread count of channel notifications
    var channelNotificationBadgeCount: Int { get }

    /// Opens the channel notifications page
    func enterChannelNotificationPage()

    /// Runs the channel wake-up fetch task; called on cold/warm launch after login
    func runChannelAwakenTask() async throws

    /// Runs the channel message sync task: waits for the latest messages and unread counts to sync, and silently syncs all message events
    func runChannelMessageSyncTask() async throws

    /// Runs the channel history fetch task; called on user login
    func runChannelHistoryTask(keyPair: KeyPair) async throws
}

func ChatServiceInstance() -> ChatServiceProtocol? {
    return ServiceCenter.shared.getServiceInstance(ChatServiceProtocol.self)
}
