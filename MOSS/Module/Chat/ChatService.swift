//
//  ChatService.swift
//  MOSS
//

import MossClientDB
import Foundation
import MossKit
import MossNostrKit

var chatService: ChatService? {
    return ChatServiceInstance() as? ChatService
}

var BARService: ChatBurnAfterReadService? {
    let chatService = ChatServiceInstance() as? ChatService
    return chatService?.barService
}

var groupService: GroupService? {
    let chatService = ChatServiceInstance() as? ChatService
    return chatService?.groupService
}

var channelService: ChannelService? {
    let chatService = ChatServiceInstance() as? ChatService
    return chatService?.channelService
}

class ChatService: MSService {

    /// burn after read service, only exists when user login
    private(set) var barService: ChatBurnAfterReadService?
    /// group service
    private(set) var groupService: GroupService?
    /// channel service
    private(set) var channelService: ChannelService?

    static var topNavigationController: UINavigationController? {
        Responder.topNavigationController
    }

    var topNavigationController: UINavigationController? {
        Responder.topNavigationController
    }

    private func _pushChatMessagePage(config: PushMessageConfiguration) {
        guard let topNavigationController else {
            return
        }
        let pageConfig = ChatMessagePageConfiguration(chatId: config.chatId, initMessageID: config.initMessageID, initMessageCreatedAt: config.initMessageCreatedAt)
        guard let messageVC = ChatMessageBaseViewController.buildMessagePage(config: pageConfig) else {
            return
        }
        let baseType = ChatMessageBaseViewController.self

        let exist = topNavigationController.viewControllers.contains { vc in
            return vc.isKind(of: baseType)
        }

        if exist && !config.allowMultipleChatPages {
            topNavigationController.popToRootViewController(animated: false)
        }

        topNavigationController.pushViewController(messageVC, animated: true)
    }
}

extension ChatService: ChatServiceProtocol {

    func configService(old: KeyPair?, new: KeyPair?) {
        if old != nil {
            barService?.cancel()
            barService = nil
            groupService = nil
            channelService = nil
        }
        if let new {
            barService = ChatBurnAfterReadService(keyPair: new)
            let userMetadata = AccountServiceInstance()?.userAccount?.metadata
            groupService = GroupService(keyPair: new, userMetadata: userMetadata)
            channelService = ChannelService(keyPair: new, userMetadata: userMetadata)
        }
    }

    func pushChatMessage(config: PushMessageConfiguration) {
        _pushChatMessagePage(config: config)
    }

    func pushChatDetail(chatId: String) {
        guard let chatEntity = ChatOpr.shared.find(id: chatId) else {
            return
        }
        switch chatEntity.type {
        case .dm:
            let dmDetailVC = DMChatDetailViewController(pubkeyHex: chatId)
            topNavigationController?.pushViewController(dmDetailVC, animated: true)
        case .channel:
            let channelDetailVC = ChannelChatDetailViewController(channelId: chatId)
            topNavigationController?.pushViewController(channelDetailVC, animated: true)
        case .group:
            let groupDetailVC = GroupChatDetailViewController(groupId: chatId)
            topNavigationController?.pushViewController(groupDetailVC, animated: true)
        case .team:
            // Team and OA chat has no detail
            break
        }
    }

    func onServiceInit() {

    }

    func retryBurnAfterReadRequest() async {
        await barService?.retryBurnAfterReadRequest()
    }

    func purgeExpiredBARMessages() async {
        await barService?.purgeExpiredBARMessages()
    }

    func purgeStaleUnreadBARMessages() async {
        await barService?.purgeStaleUnreadBARMessages()
    }
}
