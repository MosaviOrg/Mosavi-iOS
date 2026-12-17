//
//  SearchManager+Msg.swift
//  MOSS
//

import MossClientDB
import MossKit

extension SearchManager {
    typealias ChatSearchResultCompletion = ([SearchMessageModel]) -> Void

    /// Search all chat message with text
    public func searchChatMsg(
        text: String,
        limit: Int = 20,
        offset: Int = 0
    ) async -> [SearchBaseModel] {
        let result = searchOpr.searchAllMsg(text, limit: limit, offset: offset)
        return buildChatMsgModels(text: text, searchChats: result)
    }

    /// Specified Chat search message with text
    public func searchInChat(
        chatId: String,
        text: String,
        limit: Int = 20,
        offset: Int = 0,
        completion: @escaping ChatSearchResultCompletion
    ) {
        queue.async { [weak self] in
            guard let self else { return }
            let result = searchOpr.searchInChat(chatId: chatId, keyword: text, limit: limit, offset: offset)
            guard let result = result else {
                DispatchQueue.asyncMain {
                    completion([])
                }
                return
            }
            let msgModels = buildChatSearchModel(text: text, chatEntity: result.chatEntity, searchMsgs: result.searchMsgs)
            DispatchQueue.asyncMain {
                completion(msgModels)
            }
        }
    }

    func buildChatMsgModels(
        text: String,
        searchChats: [SearchOperator.SearchChat]
    ) -> [SearchBaseModel] {
        var chatMsgModels: [SearchBaseModel] = []
        searchChats.forEach { searchChat in
            guard let metadata = searchChat.metadata else {
                return
            }
            let chatID = metadata.chatId
            let chatType = metadata.chatType
            if searchChat.msgCount > 1 {
                // build chat model
                let chatModel = SearchChatModel(searchText: text, chatID: chatID, chatType: chatType)
                chatModel.updateMetadata(with: searchChat.metadata)
                chatModel.messagesCount = searchChat.msgCount
                chatMsgModels.append(chatModel)
            } else {
                // build msg model
                let msgModel = SearchMessageModel(searchText: text, chatID: chatID, chatType: chatType)
                msgModel.updateMetadata(with: searchChat.metadata)
                msgModel.updateMessage(messageEntity: searchChat.latestMsg)
                msgModel.calculateSearchTextRange()
                chatMsgModels.append(msgModel)
            }
        }
        return chatMsgModels
    }

    private func buildChatSearchModel(
        text: String,
        chatEntity: ChatEntity,
        searchMsgs: [SearchOperator.SearchChatMessage]
    ) -> [SearchMessageModel] {
        var result: [SearchMessageModel] = []
        searchMsgs.forEach { searchMsg in
            let msgModel = SearchMessageModel(searchText: text, chatID: chatEntity.id, chatType: chatEntity.type)
            msgModel.updateMetadata(with: searchMsg.metadata)
            msgModel.updateMessage(messageEntity: searchMsg.msgEntity)
            msgModel.calculateSearchTextRange()
            result.append(msgModel)
        }
        return result
    }
}
