//
//  SearchService.swift
//  MOSS
//

import Foundation
import MossKit

class SearchService: MSService {

    static var topNav: UINavigationController? {
        return Responder.topNavigationController
    }

    static func handleSearchModel(model: SearchBaseModel) {
        if let chatModel = model as? SearchChatModel {
            pushSearchMessagePage(chatID: chatModel.chatID, initSearchText: chatModel.searchText)
        } else if let msgModel = model as? SearchMessageModel {
            let config = PushMessageConfiguration(chatId: msgModel.chatID, initMessageID: msgModel.messageID, initMessageCreatedAt: msgModel.createdAt)
            ChatServiceInstance()?.pushChatMessage(config: config)
        } else if let channelModel = model as? SearchChannelModel {
            ChatServiceInstance()?.pushChannelApplyOrMessage(
                channelId: channelModel.chatID,
                onSuccess: nil,
                onFailure: nil
            )
        } else {
            // Default push to chat page
            let config = PushMessageConfiguration(chatId: model.chatID)
            ChatServiceInstance()?.pushChatMessage(config: config)
        }
    }

    static func pushSearchMessagePage(
        chatID: String,
        initSearchText: String? = nil,
        pageFrom: SearchChatMessageViewController.PageFrom = .search
    ) {
        let config = SearchChatMessageViewController.Configuration(
            chatID: chatID,
            pageFrom: pageFrom,
            initSearchText: initSearchText
        )
        let searchChatVC = SearchChatMessageViewController(config: config)
        topNav?.pushViewController(searchChatVC, animated: true)
    }
}
