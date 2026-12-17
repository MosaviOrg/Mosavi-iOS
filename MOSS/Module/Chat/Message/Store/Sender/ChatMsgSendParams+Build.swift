//
//  ChatMsgSendParams+Build.swift
//  MOSS
//

import MossClientDB
import MossNostrKit
import MossKit

extension SendMsgParams {
    /// Used to forward a server URL image message
    init(remoteImage url: URL, size: CGSize) {
        let tagExtra = EventTagExtra(
            dim: (width: Int(size.width), height: Int(size.height))
        )
        self = SendMsgParams(
            plaintext: url.absoluteString,
            messageType: .image,
            tagExtra: tagExtra
        )
    }

    /// Used to forward an encrypted server image message, reusing the original ciphertext resource.
    init(encryptedRemoteImage image: ForwardSharedItem.EncryptedImage) {
        let tagExtra = EventTagExtra(
            dim: (width: Int(image.size.width), height: Int(image.size.height)),
            thumbnail: image.thumbnail,
            fileKey: image.fileKey
        )
        self = SendMsgParams(
            plaintext: image.plaintext,
            messageType: .image,
            tagExtra: tagExtra
        )
    }

    /// Used to forward a local image message
    /// - Parameters:
    /// - localImage: relative path of the local image
    init(localImage path: String, size: CGSize, sendOriginal: Bool = false) {
        let tagExtra = EventTagExtra(
            dim: (width: Int(size.width), height: Int(size.height))
        )
        let extra = MessageMediaExtra(
            isCompressed: sendOriginal,
            isUploaded: false,
            localPath: path
        )
        self = SendMsgParams(
            plaintext: path,
            messageType: .image,
            tagExtra: tagExtra,
            extra: MessageExtra(media: extra)
        )
    }

    /// Used to forward a server URL video message
    init(remoteVideo url: URL, size: CGSize, duration: Int, cover: String?) {
        let tagExtra = EventTagExtra(
            dim: (width: Int(size.width), height: Int(size.height)),
            duration: duration,
            cover: cover
        )
        self = SendMsgParams(
            plaintext: url.absoluteString,
            messageType: .video,
            tagExtra: tagExtra
        )
    }

    /// Used to forward an encrypted server video message; the cover and the main video share the fileKey.
    init(encryptedRemoteVideo video: ForwardSharedItem.EncryptedVideo) {
        let tagExtra = EventTagExtra(
            dim: (width: Int(video.size.width), height: Int(video.size.height)),
            duration: video.duration,
            thumbnail: video.thumbnail,
            fileKey: video.fileKey
        )
        self = SendMsgParams(
            plaintext: video.plaintext,
            messageType: .video,
            tagExtra: tagExtra
        )
    }

    /// Used to forward a local video message
    /// - Parameters:
    /// - localVideo: relative path of the local video
    init(localVideo path: String, size: CGSize, duration: Int, localIdentifier: String? = nil, sendOriginal: Bool = false) {
        let tagExtra = EventTagExtra(
            dim: (width: Int(size.width), height: Int(size.height)),
            duration: duration
        )
        let extra = MessageMediaExtra(
            isCompressed: sendOriginal,
            isUploaded: false,
            localPath: path,
            localIdentifier: localIdentifier
        )
        self = SendMsgParams(
            plaintext: path,
            messageType: .video,
            tagExtra: tagExtra,
            extra: MessageExtra(media: extra)
        )
    }

    init(audio path: String, duration: Int) {
        let tagExtra = EventTagExtra(duration: duration)
        let extra = MessageMediaExtra(
            // Voice messages are not compressed
            isCompressed: true,
            isUploaded: false,
            localPath: path
        )
        self = SendMsgParams(
            plaintext: path,
            messageType: .voice,
            tagExtra: tagExtra,
            extra: MessageExtra(media: extra)
        )
    }

    /// Used to forward a server URL file message
    init(fileURL: URL, name: String, size: Int64) {
        let tagExtra = EventTagExtra(fileName: name, fileSize: size)
        self = SendMsgParams(
            plaintext: fileURL.absoluteString,
            messageType: .file,
            tagExtra: tagExtra
        )
    }

    /// Used to forward an encrypted server file message; the file body is not re-uploaded.
    init(encryptedRemoteFile file: ForwardSharedItem.EncryptedFile) {
        let tagExtra = EventTagExtra(
            fileName: file.name,
            fileSize: file.size,
            fileKey: file.fileKey
        )
        self = SendMsgParams(
            plaintext: file.plaintext,
            messageType: .file,
            tagExtra: tagExtra
        )
    }

    /// Used to forward a local file message
    /// - Parameters:
    ///  - filePath: relative path of the local file
    init(filePath: String, fileName: String, fileSize: Int64) {
        let tagExtra = EventTagExtra(fileName: fileName, fileSize: fileSize)
        let extra = MessageMediaExtra(
            // Files are not compressed
            isCompressed: true,
            isUploaded: false,
            localPath: filePath
        )
        self = SendMsgParams(
            plaintext: filePath,
            messageType: .file,
            tagExtra: tagExtra,
            extra: MessageExtra(media: extra)
        )
    }

    /// Used to forward a contact card message
    init?(contact pubkey: String) {
        guard let publicKey = PublicKey(hex: pubkey) else {
            return nil
        }
        let plaintext = Nostr.nostrPrefix + publicKey.npub
        self = SendMsgParams(plaintext: plaintext, messageType: .contactCard)
    }

    /// Used to forward a group card message
    init?(shareGroup groupCard: MessageGroupCard) {
        guard let plaintext = groupCard.toJsonString() else {
            return nil
        }
        self = SendMsgParams(plaintext: plaintext, messageType: .groupCard)
    }

    /// Used to forward a channel card message
    init?(shareChannel channelCard: MessageChannelCard) {
        guard let plaintext = channelCard.toJsonString() else {
            return nil
        }
        self = SendMsgParams(plaintext: plaintext, messageType: .channelCard)
    }
}
