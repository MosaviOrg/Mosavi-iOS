//
//  ChatMsgSender+Public.swift
//  MOSS
//

import MossClientDB
import MossKit
import MossNostrKit

extension ChatMsgSender {

    /// Sends a text message (rich text), re-editable
    func sendText(
        plaintext: String,
        originalAttributedString attrString: NSAttributedString,
        quote: (id: String, pubkey: String)? = nil,
        mentions: [String] = [],
        isMentionAll: Bool = false
    ) throws -> MessageEntity {
        let reeditData = try MessageReeditData(attributedString: attrString, quoteMessageId: quote?.id).toJsonData()
        var params = SendMsgParams(
            plaintext: plaintext,
            messageType: .text,
            quote: quote,
            extra: MessageExtra(reeditData: reeditData)
        )
        // @All has the highest priority
        if isMentionAll {
            params.tagExtra = EventTagExtra(mentionAll: true)
        } else if mentions.count > 0 {
            params.tagExtra = EventTagExtra(mentions: mentions)
        }

        return try sendMsg(params: params)
    }

    /// Sends a JSON string text message
    func sendText(
        plaintext: String,
        quote: (id: String, pubkey: String)? = nil,
        mentions: [String] = [],
        isMentionAll: Bool = false
    ) throws -> MessageEntity {
        var params = SendMsgParams(
            plaintext: plaintext,
            messageType: .text,
            quote: quote
        )
        // @All has the highest priority
        if isMentionAll {
            params.tagExtra = EventTagExtra(mentionAll: true)
        } else if mentions.count > 0 {
            params.tagExtra = EventTagExtra(mentions: mentions)
        }

        return try sendMsg(params: params)
    }

    /// Sends a local image
    /// - Parameters:
    ///  - url: relative path, FileManager.getRelativePath(fullPath)
    @discardableResult
    func sendImage(
        url: String,
        size: CGSize,
        sendOriginal: Bool = false
    ) throws -> MessageEntity {
        let params = SendMsgParams(localImage: url, size: size, sendOriginal: sendOriginal)
        return try sendMsg(params: params)
    }

    /// Sends a video
    /// - Parameters:
    ///  - url: relative path, FileManager.getRelativePath(fullPath)
    @discardableResult
    func sendVideo(
        url: String,
        size: CGSize,
        duration: Int,
        localIdentifier: String? = nil,
        sendOriginal: Bool = false
    ) throws -> MessageEntity {
        let params = SendMsgParams(localVideo: url, size: size, duration: duration, localIdentifier: localIdentifier, sendOriginal: sendOriginal)
        return try sendMsg(params: params)
    }

    /// Sends a voice message
    /// - Parameters:
    ///  - url: relative path, FileManager.getRelativePath(fullPath)
    func sendAudio(url: String, duration: Int) throws -> MessageEntity {
        let params = SendMsgParams(audio: url, duration: duration)
        return try sendMsg(params: params)
    }

    /// Sends a file
    /// - Parameters:
    ///  - path: relative path, FileManager.getRelativePath(fullPath)
    @discardableResult
    func sendFile(
        path: String,
        fileName: String,
        fileSize: Int64
    ) throws -> MessageEntity {
        let params = SendMsgParams(filePath: path, fileName: fileName, fileSize: fileSize)
        return try sendMsg(params: params)
    }

    /// Sends a group card
    func sendGroupCard(groupId: String) throws -> MessageEntity {
        guard let group = GroupMetadataOpr.shared.find(id: groupId) else {
            throw ChatMsgSendSerivceError.inputError
        }
        let createdAt = Date().currentTimestamp
        let sigText = "\(groupId)\(createdAt)\(group.version)".sha256
        let sig = try? keypair.sign(sigText)
        let messageGroupCard = MessageGroupCard(
            name: group.name,
            picture: group.avatarURL,
            groupId: group.id,
            createdAt: Int64(createdAt),
            sharedPubkey: keypair.publicKeyHex,
            sig: sig,
            version: group.version
        )
        guard let params = SendMsgParams(shareGroup: messageGroupCard) else {
            throw ChatMsgSendSerivceError.inputError
        }
        return try sendMsg(params: params)
    }

    /// Sends a contact card
    func sendContactCard(pubkey: String) throws -> MessageEntity {
        guard let params = SendMsgParams(contact: pubkey) else {
            throw ChatMsgSendSerivceError.inputError
        }
        return try sendMsg(params: params)
    }
}
