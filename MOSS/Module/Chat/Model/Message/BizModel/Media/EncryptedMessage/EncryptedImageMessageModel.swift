//
//  EncryptedImageMessageModel.swift
//  MOSS
//

import MossClientDB
import Foundation
import MossClientNet
import MossNostrKit
import SDWebImage

final class EncryptedImageMessageModel: MessageImageModel, EncryptedMessageModelProtocol {
    private(set) var encryptedSource: EncryptedMessageSource?

    override func updateWithEntity(entity: MessageEntity) {
        super.updateWithEntity(entity: entity)
        encryptedSource = EncryptedMessageSourceBuilder.buildSource(from: entity)
    }

    override var originalImageURL: URL? {
        guard let encryptedSource else {
            return nil
        }
        return EncryptedMessageImageSDWebImage.cacheURL(source: encryptedSource, thumbnail: false)
    }

    var encryptedOriginalImageURL: URL? {
        guard let encryptedSource else {
            return nil
        }
        return EncryptedMessageImageSDWebImage.remoteURL(source: encryptedSource, thumbnail: false)
    }

    var encryptedOriginalImageContext: [SDWebImageContextOption: Any]? {
        guard let encryptedSource else {
            return nil
        }
        return EncryptedMessageImageSDWebImage.context(source: encryptedSource, thumbnail: false)
    }

    override var imageCachePath: String? {
        guard let encryptedSource else {
            return nil
        }
        return EncryptedMessageImageSDWebImage.cachePath(source: encryptedSource, thumbnail: false)
    }

    override var imageCacheExists: Bool {
        guard let encryptedSource else {
            return false
        }
        return EncryptedMessageImageSDWebImage.cacheExists(source: encryptedSource, thumbnail: false)
    }

    override var thumbImageURL: URL? {
        guard let encryptedSource else {
            return nil
        }
        return EncryptedMessageImageSDWebImage.cacheURL(source: encryptedSource, thumbnail: true)
    }

    var encryptedThumbImageURL: URL? {
        guard let encryptedSource else {
            return nil
        }
        return EncryptedMessageImageSDWebImage.remoteURL(source: encryptedSource, thumbnail: true)
    }

    var encryptedThumbImageContext: [SDWebImageContextOption: Any]? {
        guard let encryptedSource else {
            return nil
        }
        return EncryptedMessageImageSDWebImage.context(source: encryptedSource, thumbnail: true)
    }

    var encryptedPreviewThumbImageContext: [SDWebImageContextOption: Any]? {
        guard let encryptedSource else {
            return nil
        }
        // Even when the preview page shows thumbnail resources, do not decode at 320px, to avoid blurry large-image previews.
        return EncryptedMessageImageSDWebImage.context(
            source: encryptedSource,
            thumbnail: true,
            usesThumbnailPixelSize: false
        )
    }

    override var thumbCachePath: String? {
        guard let encryptedSource else {
            return nil
        }
        return EncryptedMessageImageSDWebImage.cachePath(source: encryptedSource, thumbnail: true)
    }

    override var thumbCacheExists: Bool {
        guard let encryptedSource else {
            return false
        }
        return EncryptedMessageImageSDWebImage.cacheExists(source: encryptedSource, thumbnail: true)
    }
}
