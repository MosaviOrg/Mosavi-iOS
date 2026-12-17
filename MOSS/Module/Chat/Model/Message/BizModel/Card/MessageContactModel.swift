//
//  MessageContactModel.swift
//  MOSS
//

import MossClientNet
import MossClientDB
import MossClientRelay
import UIKit
import MossNostrKit

class MessageContactModel: MessageModel {

    var contactPubkey: PublicKey?
    var contactName: String?
    var contactAvatarURL: URL?

    override var quoteText: String {
        let prefix = super.quoteText
        return prefix + "[\("message_tag_contact".localized)]"
    }

    override var cellQuoteText: String {
        let prefix = super.cellQuoteText
        return prefix + "👤" + (contactName ?? "")
    }

    override var innerPubkey: String? {
        return contactPubkey?.hex
    }

    override func updateWithEntity(entity: MessageEntity) {
        super.updateWithEntity(entity: entity)
        var newText = entity.plaintext
        if newText.hasPrefix(Nostr.nostrPrefix) {
            newText = String(newText.dropFirst(Nostr.nostrPrefix.count))
        }
        var publicKey: PublicKey?
        if newText.isValidNpub {
            publicKey = PublicKey(npub: newText)
        } else if newText.isValidPubkeyHex {
            publicKey = PublicKey(hex: newText)
        }
        contactPubkey = publicKey
        updateContactCard()
    }

    override func updateInnerUser() {
        updateContactCard()
    }

    func updateContactCard() {
        guard let publicKey = contactPubkey else {
            return
        }
        if let userEntity = UserMetadataOpr.shared.find(pubkey: publicKey.hex) {
            contactName = userEntity.userName
            contactAvatarURL = userEntity.pictureURL
            metadataFetchQueue.add(pubkey: publicKey.hex, lastFetchAt: userEntity.lastFetchAt)
        } else {
            contactName = NostrUtils.shortenPubkey(publicKey.hex)
            metadataFetchQueue.add(pubkey: publicKey.hex)
        }
    }

    let CARD_WIDTH = 234.0
    let CARD_HEIGHT = 76.0
    override func calculateLayout() {
        super.calculateLayout()
        layoutModel.containerSize = .init(width: CARD_WIDTH, height: CARD_HEIGHT)
    }

    override var debugDescription: String {
        var result = ""
        result += "contactPubkey: \(contactPubkey?.hex ?? "")\n"
        result += "contactName: \(contactName ?? "")\n"
        result += super.debugDescription
        return result
    }
}
