//
//  ChatForwardManager.swift
//  MOSS
//

import MossClientDB
import MossKit
import MossNostrKit

protocol ChatForwardManagerDelegate: AnyObject {
    func didFinishRefreshChatList()
}

class ChatForwardManager {
    weak var delegate: ChatForwardManagerDelegate?

    let sharedData: ForwardSharedData
    init(sharedData: ForwardSharedData) {
        self.sharedData = sharedData
        refreshChatList()
    }

    // MARK: - Chat Data

    var stickyChatData: [ForwardChatModel] = []
    var chatData: [ForwardChatModel] = []

    func refreshChatList() {
        let list = ChatOpr.shared.list()
        let summaryChatIds = list.map(\.id)
        let messageSummaries = MessageOpr.shared.getChatListMessageSummaries(
            chatIds: summaryChatIds
        )
        var _stickyChatData: [ChatModel] = []
        var _chatData: [ChatModel] = []
        list.forEach { entity in
            let model = ChatModel(entity: entity)
            if let summary = messageSummaries[entity.id] {
                model.applyChatListMessageSummary(summary)
            }
            if model.isSticky {
                _stickyChatData.append(model)
            } else {
                _chatData.append(model)
            }
        }

        reloadChatData(chatData: _chatData, stickyChatData: _stickyChatData)
    }

    private func reloadChatData(chatData: [ChatModel], stickyChatData: [ChatModel]) {
        // sort
        let _chatData = chatData.sorted { model1, model2 in
            return model1.chatTime > model2.chatTime
        }
        self.chatData = _chatData.compactMap { model in
            return forwardAvailableChats(model: model)
        }

        let _stickyChatData = stickyChatData.sorted(by: { model1, model2 in
            return model1.chatTime > model2.chatTime
        })
        self.stickyChatData = _stickyChatData.compactMap { model in
            return forwardAvailableChats(model: model)
        }

        // reload UI
        DispatchQueue.asyncMain { [weak self] in
            self?.delegate?.didFinishRefreshChatList()
        }
    }

    /// Some chats may not support forwarding, e.g. groups I am not in, or team accounts
    private func forwardAvailableChats(model: ChatModel) -> ForwardChatModel? {
        if model.chatType == .dm {
            return ForwardChatModel(chatModel: model)
        }
        if model.chatType == .group,
            GroupMemberOpr.shared.findSelf(groupId: model.chatID) != nil {
            // Filter out groups I am not in
            return ForwardChatModel(chatModel: model)
        }
        if model.chatType == .channel,
           ChannelMemberOpr.shared.findSelf(channelId: model.chatID) != nil {
            // Filter out channels I am not in
            return ForwardChatModel(chatModel: model)
        }
        return nil
    }

    // MARK: - Send

    func sendMsg(chatModels: [ForwardChatModel], text: String?) {
        // The channel state may have changed by the time sending is confirmed; recompute the disabled state and skip targets that cannot be sent to.
        let sendableChatModels = chatModels.filter { model in
            model.refreshDisableReason()
            return model.isEnabled
        }
        sendableChatModels.forEach { model in
            sharedData.items.forEach { item in
                switch item {
                case .text(let text):
                    try? sendText(text: text, model: model)
                case .url(let url):
                    try? sendText(text: url.absoluteString, model: model)
                case .image(let image):
                    try? sendImage(image: image, model: model)
                case .video(let video):
                    try? sendVideo(video: video, model: model)
                case .file(let file):
                    try? sendFile(file: file, model: model)
                case .contact(let pubkey):
                    try? sendContact(pubkey: pubkey, model: model)
                case .groupShare(let groupCard):
                    try? sendGroupCard(card: groupCard, model: model)
                case .channelShare(let channelCard):
                    try? sendChannelCard(card: channelCard, model: model)
                }
            }
            let trimmedText = text?.trimmed
            if let trimmedText, trimmedText.count > 0 {
                try? sendText(text: trimmedText, model: model)
            }
        }
    }
}
