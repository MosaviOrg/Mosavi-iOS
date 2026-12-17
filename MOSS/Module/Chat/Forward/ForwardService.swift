//
//  ForwardService.swift
//  MOSS
//

import MossClientDB
import MossKit
import MossNostrKit

var forwardService: ForwardService? {
    return ForwardServiceInstance as? ForwardService
}

class ForwardService: MSService {

    weak var forwarRootVC: ChatBaseNavigationController?

    func onServiceInit() {

    }

    func presentMessageForwardPage(messageID: String) {
        guard let messageEntity = MessageOpr.shared.find(id: messageID) else {
            ChatELog("presentMessageForwardPage failed: message not found")
            return
        }

        let item: ForwardSharedItem?
        switch messageEntity.type {
        // Locally extended readable text message; sent as a normal text message when forwarding.
        case .text, .greeting, .startChat:
            item = makeTextForwardItem(messageEntity)
        case .image:
            item = makeImageForwardItem(messageEntity)
        case .video:
            item = makeVideoForwardItem(messageEntity)
        case .file:
            item = makeFileForwardItem(messageEntity)
        case .contactCard:
            item = makeContactForwardItem(messageEntity)
        case .groupCard:
            item = makeGroupForwardItem(messageEntity)
        case .channelCard:
            item = makeChannelForwardItem(messageEntity)
        default:
            ChatELog("presentMessageForwardPage failed: unsupported message type \(messageEntity.type)")
            item = nil
        }

        guard let forwardItem = item else { return }

        presentForwardPage(.init(singleItem: forwardItem))
    }

    func presentForwardPage(_ data: ForwardSharedData) {
        if let forwarRootVC = self.forwarRootVC {
            forwarRootVC.dismiss(animated: true) { [weak self] in
                self?._presentForwardPage(data: data)
            }
        } else {
            self._presentForwardPage(data: data)
        }
    }

    private func _presentForwardPage(data: ForwardSharedData) {
        ChatILog("ForwardService presentForwardPage data count: \(data.count)")
        let vc = ChatForwardViewController(data: data)
        let rootVC = ChatBaseNavigationController(rootViewController: vc)
        var topVC: UIViewController? = Responder.topNavigationController
        if topVC == nil {
            topVC = Responder.topViewController
        }
        topVC?.present(rootVC, animated: true)
        self.forwarRootVC = rootVC
    }
}

private extension ForwardService {

    func makeTextForwardItem(_ message: MessageEntity) -> ForwardSharedItem {
        .text(message.plaintext)
    }

    func makeImageForwardItem(_ message: MessageEntity) -> ForwardSharedItem? {
        if message.tagExtra?.fileKey != nil {
            return makeEncryptedImageForwardItem(message)
        }

        guard let url = URL(string: message.plaintext) else {
            ChatELog("presentMessageForwardPage failed: invalid image url")
            return nil
        }
        let size = CGSize(
            width: message.dim?.width ?? 0,
            height: message.dim?.height ?? 0
        )
        return .image(.remote(url: url, size: size))
    }

    func makeVideoForwardItem(_ message: MessageEntity) -> ForwardSharedItem? {
        if message.tagExtra?.fileKey != nil {
            return makeEncryptedVideoForwardItem(message)
        }

        guard let url = URL(string: message.plaintext) else {
            ChatELog("presentMessageForwardPage failed: invalid video url")
            return nil
        }
        let size = CGSize(
            width: message.dim?.width ?? 0,
            height: message.dim?.height ?? 0
        )
        let duration = message.duration ?? 0
        return .video(.remote(url: url,
                              size: size,
                              duration: duration,
                              cover: message.coverURL))
    }

    func makeFileForwardItem(_ message: MessageEntity) -> ForwardSharedItem? {
        if message.tagExtra?.fileKey != nil {
            return makeEncryptedFileForwardItem(message)
        }

        guard let url = URL(string: message.plaintext) else {
            ChatELog("presentMessageForwardPage failed: invalid file url")
            return nil
        }
        let name = message.tagExtra?.fileName ?? ""
        let size = message.tagExtra?.fileSize ?? 0
        return .file(.remote(url: url,
                             name: name,
                             size: size))
    }

    func makeEncryptedImageForwardItem(_ message: MessageEntity) -> ForwardSharedItem? {
        guard let tagExtra = message.tagExtra, let fileKey = tagExtra.fileKey else {
            return nil
        }
        guard isValidEncryptedFileKey(fileKey) else {
            ChatELog("presentMessageForwardPage failed: invalid encrypted image fileKey")
            return nil
        }
        let size = CGSize(
            width: tagExtra.dim?.width ?? 0,
            height: tagExtra.dim?.height ?? 0
        )
        let image = ForwardSharedItem.EncryptedImage(
            plaintext: message.plaintext,
            fileKey: fileKey,
            thumbnail: tagExtra.thumbnail ?? tagExtra.cover,
            size: size
        )
        return .image(.encryptedRemote(image))
    }

    func makeEncryptedVideoForwardItem(_ message: MessageEntity) -> ForwardSharedItem? {
        guard let tagExtra = message.tagExtra, let fileKey = tagExtra.fileKey else {
            return nil
        }
        guard isValidEncryptedFileKey(fileKey) else {
            ChatELog("presentMessageForwardPage failed: invalid encrypted video fileKey")
            return nil
        }
        let size = CGSize(
            width: tagExtra.dim?.width ?? 0,
            height: tagExtra.dim?.height ?? 0
        )
        let video = ForwardSharedItem.EncryptedVideo(
            plaintext: message.plaintext,
            fileKey: fileKey,
            thumbnail: tagExtra.thumbnail ?? tagExtra.cover,
            size: size,
            duration: tagExtra.duration ?? 0
        )
        return .video(.encryptedRemote(video))
    }

    func makeEncryptedFileForwardItem(_ message: MessageEntity) -> ForwardSharedItem? {
        guard let tagExtra = message.tagExtra, let fileKey = tagExtra.fileKey else {
            return nil
        }
        guard isValidEncryptedFileKey(fileKey) else {
            ChatELog("presentMessageForwardPage failed: invalid encrypted file fileKey")
            return nil
        }
        let file = ForwardSharedItem.EncryptedFile(
            plaintext: message.plaintext,
            fileKey: fileKey,
            name: tagExtra.fileName ?? "",
            size: tagExtra.fileSize ?? 0
        )
        return .file(.encryptedRemote(file))
    }

    func isValidEncryptedFileKey(_ fileKey: String) -> Bool {
        guard let data = Data(base64Encoded: fileKey) else {
            return false
        }
        return data.count == 32
    }

    func makeContactForwardItem(_ message: MessageEntity) -> ForwardSharedItem {
        var pubkey = message.plaintext
        if pubkey.hasPrefix(Nostr.nostrPrefix) {
            pubkey = String(pubkey.dropFirst(Nostr.nostrPrefix.count))
        }
        if pubkey.isValidNpub, let publicKey = PublicKey(npub: pubkey) {
            pubkey = publicKey.hex
        }
        return .contact(pubkey)
    }

    func makeGroupForwardItem(_ message: MessageEntity) -> ForwardSharedItem? {
        guard let groupCard = try? message.plaintext.parse(to: MessageGroupCard.self) else {
            ChatELog("presentMessageForwardPage failed: invalid groupCard content")
            return nil
        }
        return .groupShare(groupCard)
    }

    func makeChannelForwardItem(_ message: MessageEntity) -> ForwardSharedItem? {
        guard let channelCard = try? message.plaintext.parse(to: MessageChannelCard.self) else {
            ChatELog("presentMessageForwardPage failed: invalid channelCard content")
            return nil
        }
        return .channelShare(channelCard)
    }
}
