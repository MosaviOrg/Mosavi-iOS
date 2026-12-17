//
//  MessageManager.swift
//  MOSS
//

import MossClientDB
import Foundation
import OrderedCollections
import MossNostrKit
import MossKit

struct MessageManagerConfiguration {
    let keyPair: KeyPair
    let chatId: String
    let chatType: ChatType

    var initMessageId: String?
    var initMessageCreatedAt: Int64?

    static func `default`(chatId: String, chatType: ChatType) -> MessageManagerConfiguration? {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return nil
        }
        return Self.init(keyPair: keyPair, chatId: chatId, chatType: chatType)
    }
}

class MessageManager {
    weak var vc: ChatMessageBaseViewController?

    let config: MessageManagerConfiguration
    init(config: MessageManagerConfiguration) {
        self.config = config

        var fetcherConfig = ChatMsgFetcherConfiguration(chatId: config.chatId, chatType: config.chatType)
        fetcherConfig.initMessageId = config.initMessageId
        fetcherConfig.initMessageCreatedAt = config.initMessageCreatedAt
        fetcher = ChatMsgFetcher(config: fetcherConfig)

        sender = ChatMsgSender(chatId: config.chatId, chatType: config.chatType, keyPair: config.keyPair)
        msgOperator = ChatMsgOperator(chatId: config.chatId, chatType: config.chatType, keyPair: config.keyPair, chatMsgSender: sender)
        chatOperator = ChatOperator(keyPair: config.keyPair)
        initManager()
        addObserver()
    }

    private func initManager() {
        MessageModelType.allCases.forEach { type in
            type.modelClass.onInitialize()
        }
        // Update chat isHide and readAt
        chatOperator.unHide(id: chatId)
        fetcher.delegate = self
    }

    deinit {
        // Update chat last readAt
        ChatILog("MessageManager deinit")
        fetcher.cancelAllTasks()
        chatOperator.updateLastReadAt(id: chatId)
    }

    // MARK: - Property

    var fetcher: ChatMsgFetcher
    let sender: ChatMsgSender
    let msgOperator: ChatMsgOperator
    let chatOperator: ChatOperator

    var keyPair: KeyPair {
        return config.keyPair
    }
    var chatId: String {
        return config.chatId
    }
    var chatType: ChatType {
        return config.chatType
    }

    // MARK: - Data

    let queue = DispatchQueue(label: "com.moss.messageManager", qos: .default)
    private let lock = NSLock()

    /// Ordered message data; since the list is inverted, it is in reverse chronological order, i.e. newest to oldest
    private(set) var orderedData: OrderedSet<MessageModel> = []
    var data: [MessageModel] {
        lock.lock()
        defer { lock.unlock() }
        return orderedData.elements
    }

    func safeSetData(models: OrderedSet<MessageModel>) {
        lock.lock()
        defer { lock.unlock() }
        orderedData = models
    }

    var chatEntity: ChatEntity? {
        return ChatOpr.shared.find(id: chatId)
    }

    var showMemberName: Bool {
        switch config.chatType {
        case .channel:
            let channelEntity = ChannelMetadataOpr.shared.find(id: config.chatId)
            return channelEntity?.onScreenNames == true
        case .group:
            let groupEntity = GroupMetadataOpr.shared.find(id: config.chatId)
            return groupEntity?.onScreenNames == true
        default:
            return false
        }
    }
}
