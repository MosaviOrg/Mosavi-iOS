//
//  ChatBar+Edit.swift
//  MOSS
//

import MossClientDB

extension ChatBar {
    func reedit(model: MessageRecallModel) {
        ChatILog("ChatBar reedit message id: \(model.messageID), createdAt: \(model.date)")
        guard let reeditData = model.reeditData else {
            ChatELog("ChatBar reedit: reeditData is nil")
            return
        }
        // Switch to keyboard input mode
        beginKeyboardInput()

        let attrString = reeditData.toAttributedString()
        appendText(attrString)
        if let quoteMessageID = reeditData.quoteMessageId {
            updateQuoteMessage(with: quoteMessageID)
        }
    }

    func updateQuoteMessage(with messageID: String) {
        guard let entity = MessageOpr.shared.find(id: messageID) else {
            ChatILog("ChatBar updateQuoteMessage: Message not found for id \(messageID)")
            return
        }
        if entity.deletedAt > 0 {
            ChatILog("ChatBar updateQuoteMessage: Message is deleted for id \(messageID)")
            return  // Message is deleted
        }
        if entity.type == .recall {
            ChatILog("ChatBar updateQuoteMessage: Message is recalled for id \(messageID)")
            return  // Message is recalled
        }
        let currentTime = Int64(Date().currentTimestamp)
        if let burnAt = entity.burnAt, burnAt > 0, burnAt < currentTime {
            ChatILog("ChatBar updateQuoteMessage: Message is burned for id \(messageID)")
            return  // Message is burned
        }

        let model = entity.transformModel(chatId: entity.chatId, chatType: entity.chatType)
        quoteMessageModel = model
    }
}
