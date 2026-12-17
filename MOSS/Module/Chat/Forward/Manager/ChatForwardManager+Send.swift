//
//  ChatForwardManager+Send.swift
//  MOSS
//

import MossKit
import AVFoundation

extension ChatForwardManager {
    func sendText(text: String, model: ForwardChatModel) throws {
        let params = SendMsgParams(plaintext: text, messageType: .text)
        try ChatMsgSender.sendMsg(chatId: model.chatId, chatType: model.chatType, params: params)
    }

    func sendImage(image: ForwardSharedItem.Image,
                   model: ForwardChatModel) throws {
        let params: SendMsgParams
        switch image {
        case .local(let url):
            let fullPath = url.path
            let relativePath = FileManager.getRelativePath(fullPath)
            let size = UIImage.size(at: url) ?? .zero
            params = SendMsgParams(localImage: relativePath, size: size, sendOriginal: true)
        case .remote(let url, let size):
            params = SendMsgParams(remoteImage: url, size: size)
        case .encryptedRemote(let image):
            params = SendMsgParams(encryptedRemoteImage: image)
        }

        try ChatMsgSender.sendMsg(chatId: model.chatId, chatType: model.chatType, params: params)
    }

    func sendVideo(video: ForwardSharedItem.Video,
                   model: ForwardChatModel) throws {
        let params: SendMsgParams
        switch video {
        case .local(let url):
            let fullPath = url.path
            let relativePath = FileManager.getRelativePath(fullPath)
            let asset = AVURLAsset(url: url)
            let videoTrack = asset.tracks(withMediaType: .video).first
            let size = displaySize(for: videoTrack)
            let durationInSeconds = CMTimeGetSeconds(asset.duration)
            let duration = Int(durationInSeconds * 1000)
            params = SendMsgParams(localVideo: relativePath, size: size, duration: duration, sendOriginal: true)
        case .remote(let url, let size, let duration, let cover):
            params = SendMsgParams(remoteVideo: url, size: size, duration: duration, cover: cover?.absoluteString)
        case .encryptedRemote(let video):
            params = SendMsgParams(encryptedRemoteVideo: video)
        }

        try ChatMsgSender.sendMsg(chatId: model.chatId, chatType: model.chatType, params: params)
    }

    func sendFile(file: ForwardSharedItem.File, model: ForwardChatModel) throws {
        let params: SendMsgParams
        switch file {
        case .local(let url, let name):
            let fullPath = url.path
            let relativePath = FileManager.getRelativePath(fullPath)
            let fileSize = FileManager.getFileSize(url) ?? 0
            params = SendMsgParams(filePath: relativePath, fileName: name, fileSize: fileSize)
        case .remote(let url, let name, let size):
            params = SendMsgParams(fileURL: url, name: name, size: size)
        case .encryptedRemote(let file):
            params = SendMsgParams(encryptedRemoteFile: file)
        }

        try ChatMsgSender.sendMsg(chatId: model.chatId, chatType: model.chatType, params: params)
    }

    func sendContact(pubkey: String, model: ForwardChatModel) throws {
        guard let params = SendMsgParams(contact: pubkey) else {
            return
        }
        try ChatMsgSender.sendMsg(chatId: model.chatId, chatType: model.chatType, params: params)
    }

    func sendGroupCard(card: MessageGroupCard, model: ForwardChatModel) throws {
        guard let params = SendMsgParams(shareGroup: card) else {
            return
        }
        try ChatMsgSender.sendMsg(chatId: model.chatId, chatType: model.chatType, params: params)
    }

    func sendChannelCard(card: MessageChannelCard, model: ForwardChatModel) throws {
        guard let params = SendMsgParams(shareChannel: card) else {
            return
        }
        try ChatMsgSender.sendMsg(chatId: model.chatId, chatType: model.chatType, params: params)
    }
}

private extension ChatForwardManager {
    func displaySize(for videoTrack: AVAssetTrack?) -> CGSize {
        guard let videoTrack else {
            return .zero
        }

        // Portrait videos are usually encoded as landscape frames, with preferredTransform marking the rotation.
        // Use the display size after applying the rotation, so naturalSize width/height do not contradict the actual orientation.
        let transformedSize = videoTrack.naturalSize.applying(videoTrack.preferredTransform)
        return CGSize(
            width: abs(transformedSize.width),
            height: abs(transformedSize.height)
        )
    }
}
