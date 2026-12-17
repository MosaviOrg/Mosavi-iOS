//
//  EncryptedVideoMessageModel.swift
//  MOSS
//

import MossClientDB
import Foundation
import MossClientNet
import MossNostrKit
import SDWebImage

final class EncryptedVideoMessageModel: MessageVideoModel, EncryptedMessageModelProtocol {
    private(set) var encryptedSource: EncryptedMessageSource?

    override func updateWithEntity(entity: MessageEntity) {
        super.updateWithEntity(entity: entity)
        encryptedSource = EncryptedMessageSourceBuilder.buildSource(from: entity)
    }

    override var remoteVideoURL: URL? {
        // Encrypted video does not use the local HTTP proxy; the remote ciphertext is read through ResourceLoader instead.
        // remoteVideoURL provides the unencrypted video URL, which cannot be used directly here.
        return nil
    }

    override var coverDisplayURL: URL? {
        guard let encryptedSource else {
            return nil
        }
        return EncryptedMessageImageSDWebImage.cacheURL(source: encryptedSource, thumbnail: true)
    }

    var encryptedCoverImageURL: URL? {
        guard let encryptedSource else {
            return nil
        }
        return EncryptedMessageImageSDWebImage.remoteURL(source: encryptedSource, thumbnail: true)
    }

    var encryptedCoverImageContext: [SDWebImageContextOption: Any]? {
        guard let encryptedSource else {
            return nil
        }
        return EncryptedMessageImageSDWebImage.context(source: encryptedSource, thumbnail: true)
    }

    var encryptedPreviewCoverImageContext: [SDWebImageContextOption: Any]? {
        guard let encryptedSource else {
            return nil
        }
        // The preview page cover is not decoded at 320px, to avoid blurry large-image previews.
        return EncryptedMessageImageSDWebImage.context(
            source: encryptedSource,
            thumbnail: true,
            usesThumbnailPixelSize: false
        )
    }

    override var videoCoverCacheExists: Bool {
        coverDisplayURL != nil
    }

    override var videoCoverCachePathURL: URL? {
        coverDisplayURL
    }

    override func fetchVideoThumbnail() {
        // Encrypted video covers are no longer extracted locally from the video file; the `_thumb` download result is used instead.
        // Because the video is encrypted, the cover cannot be extracted directly from the video file.
    }

    func downloadCover() async throws -> URL {
        guard let encryptedSource else {
            throw EncryptedMessageError.invalidPath
        }
        return try await EncryptedMessageImageSDWebImage.loadImage(source: encryptedSource, thumbnail: true)
    }

    func buildStreamingPlayerItem() -> EncryptedStreamingPlayerItem? {
        guard let encryptedSource else {
            return nil
        }
        return EncryptedStreamingPlayerItem(
            source: encryptedSource,
            transportPolicy: .ktvCipherCache,
            encryptedMediaChunkSize: AppSettings.Upload.chunkSizeForVideo
        )
    }
}
