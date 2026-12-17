//
//  MessageGroupCardModel.swift
//  MOSS
//

import MossClientDB
import Foundation
import MossKit

class MessageGroupCardModel: MessageModel {
    var card: MessageGroupCard?
    var groupId: String? {
        return card?.groupId
    }
    var groupName: String? {
        return card?.name
    }
    var groupAvatarURL: URL? {
        return card?.picture
    }
    /// Username of sharedPubkey in the card
    var groupSharedUserName: String?

    override var quoteText: String {
        let prefix = super.quoteText
        return prefix + "[\("message_tag_group_card".localized)]"
    }

    override var cellQuoteText: String {
        let prefix = super.cellQuoteText
        return prefix + "👥 " + "group_invitation_sender".localized
    }

    override var innerPubkey: String? {
        return card?.sharedPubkey
    }

    override func updateWithEntity(entity: MessageEntity) {
        super.updateWithEntity(entity: entity)

        let plaintext = entity.plaintext
        self.card = try? plaintext.parse(to: MessageGroupCard.self)
        if let sharedPubkey = card?.sharedPubkey {
            let sharedUser = UserMetadataOpr.shared.find(pubkey: sharedPubkey)
            self.groupSharedUserName = sharedUser?.userName
        }
    }

    let CARD_WIDTH = 234.0
    let CARD_HEIGHT = 90.0
    override func calculateLayout() {
        super.calculateLayout()
        layoutModel.containerSize = .init(width: CARD_WIDTH, height: CARD_HEIGHT)
    }

    override var debugDescription: String {
        var result = ""
        result += "GroupCard: \(String(describing: card))\n"
        result += super.debugDescription
        return result
    }
}
