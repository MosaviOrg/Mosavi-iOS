//
//  ChatTabChatCell+Delegate.swift
//  MOSS
//

import Foundation

extension ChatTabChatCell: ChatModelDelegate {
    func modelDidUpdate(model: ChatModel) {
        guard chatModel?.chatID == model.chatID else {
            return
        }
        updateModel(model: model)
    }
}
