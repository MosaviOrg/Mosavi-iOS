//
//  MessageIncompatibleModel.swift
//  MOSS
//

import MossClientDB

class MessageIncompatibleModel: MessageTextModel {
    override func updateWithEntity(entity: MessageEntity) {
        // Inherits from MessageTextModel
        // MessageTextModel parses entity.parsedTexts to render the message
        // so entity.parsedTexts needs to be overridden here
        overrideEntity(entity: entity)
        super.updateWithEntity(entity: entity)
    }

    private func overrideEntity(entity: MessageEntity) {
        let plaintext = entity.fallbackText
        let parsedTexts: [ParsedText] = [.text(content: plaintext)]
        // Override
        entity.plaintext = plaintext
        entity.parsedTexts = parsedTexts
    }
}
