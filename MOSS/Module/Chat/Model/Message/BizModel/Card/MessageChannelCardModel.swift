//
//  MessageChannelCardModel.swift
//  MOSS
//

import MossClientDB
import Foundation

class MessageChannelCardModel: MessageModel {
    var card: MessageChannelCard?

    var channelId: String {
        return card?.channelId ?? ""
    }

    var channelName: String? {
        return card?.name
    }

    var channelAvatarURL: URL? {
        return card?.pictureURL
    }

    var descText: String {
        var name = userModel.userName
        if name.count > 12 {
            name = String(name.prefix(12)) + "..."
        }
        return card?.descText(userName: name) ?? ""
    }

    override var quoteText: String {
        let prefix = super.quoteText
        return prefix + "[\("message_tag_channel_card".localized)]"
    }

    override var cellQuoteText: String {
        let prefix = super.cellQuoteText
        return prefix + "#️⃣ " + "message_tag_channel_card".localized
    }

    override func updateWithEntity(entity: MessageEntity) {
        super.updateWithEntity(entity: entity)
        card = try? entity.plaintext.parse(to: MessageChannelCard.self)
    }

    let CARD_WIDTH = 234.0
    let CARD_HEIGHT = 74.0
    override func calculateLayout() {
        super.calculateLayout()
        layoutModel.containerSize = .init(width: CARD_WIDTH, height: CARD_HEIGHT)
    }

    override var debugDescription: String {
        var result = ""
        result += "ChannelCard: \(String(describing: card))\n"
        result += super.debugDescription
        return result
    }
}
