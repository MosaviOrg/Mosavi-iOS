//
//  SearchChatModel.swift
//  MOSS
//

import Foundation

class SearchChatModel: SearchBaseModel {
    var messagesCount: Int = 0

    var descText: String {
        if messagesCount > 999 {
            return "999+ \("search_chat_history_message_count".localized)"
        }
        return "\(messagesCount) \("search_chat_history_message_count".localized)"
    }
}
