//
//  ChatMediaPreviewViewController+Encryption.swift
//  MOSS
//

import MossClientUI
import MossClientCore
import JXPhotoBrowser
import MossClientNet
import MossKit
import SDWebImage
import UIKit

extension ChatMediaPreviewViewController {

    /// Encrypted images show the decrypted local thumbnail first; the original-image button then triggers the full download.
    func reloadEncryptedImageCell(cell: PhotoBrowserImageCell, imageModel: EncryptedImageMessageModel) {
        if imageModel.localFileExists, let localPathURL = imageModel.localPathURL {
            let image = UIImage(contentsOfFile: localPathURL.path)
            cell.imageView.sd_setImage(with: localPathURL, placeholderImage: image)
            return
        }
        if imageModel.imageCacheExists, let imageCachePath = imageModel.imageCachePath {
            let image = UIImage(contentsOfFile: imageCachePath)
            cell.imageView.sd_setImage(
                with: imageModel.encryptedOriginalImageURL,
                placeholderImage: image,
                context: imageModel.encryptedOriginalImageContext
            )
            return
        }
        if imageModel.thumbCacheExists, let thumbCachePath = imageModel.thumbCachePath {
            let image = UIImage(contentsOfFile: thumbCachePath)
            cell.imageView.sd_setImage(
                with: imageModel.encryptedThumbImageURL,
                placeholderImage: image,
                context: imageModel.encryptedPreviewThumbImageContext
            )
            return
        }

        cell.imageView.image = nil
        let messageID = imageModel.messageID
        cell.accessibilityIdentifier = messageID
        guard let thumbURL = imageModel.encryptedThumbImageURL,
            let context = imageModel.encryptedPreviewThumbImageContext
        else {
            return
        }
        cell.imageView.sd_setImage(
            with: thumbURL,
            placeholderImage: nil,
            context: context,
            progress: nil,
            completed: { [weak cell] image, error, _, url in
                guard let cell, cell.accessibilityIdentifier == messageID, url == thumbURL else {
                    return
                }
                if image == nil || error != nil {
                    MSLogger.error("Encrypted preview image thumbnail download failed: \(String(describing: error))", category: .network)
                }
            }
        )
    }

    /// Encrypted videos build the AVPlayerItem via remote Range requests + on-the-fly decryption, without a local proxy.
    func reloadEncryptedVideoCell(cell: PhotoBrowserVideoCell, videoModel: EncryptedVideoMessageModel, context: ReloadCellContext) {
        if videoModel.videoCoverCacheExists, let localCoverURL = videoModel.videoCoverCachePathURL {
            cell.imageView.sd_setImage(with: localCoverURL)
        } else {
            cell.imageView.image = UIImage()
            let messageID = videoModel.messageID
            cell.accessibilityIdentifier = messageID
            if let coverURL = videoModel.encryptedCoverImageURL, let context = videoModel.encryptedPreviewCoverImageContext {
                cell.imageView.sd_setImage(
                    with: coverURL,
                    placeholderImage: nil,
                    context: context,
                    progress: nil,
                    completed: { [weak cell] image, error, _, url in
                        guard let cell, cell.accessibilityIdentifier == messageID, url == coverURL else {
                            return
                        }
                        if image == nil || error != nil {
                            MSLogger.error("Encrypted preview video cover download failed: \(String(describing: error))", category: .network)
                        }
                    }
                )
            }
        }

        cell.videoSize = .init(width: videoModel.videoWidth, height: videoModel.videoHeight)
        // Only the current page triggers video loading, to avoid preloading videos on other pages
        if context.index != context.currentIndex {
            return
        }

        let streamingItem = encryptedVideoStreamingItem(for: videoModel)
        cell.updateVideo(
            localVideoPathURL: videoModel.localPathURL,
            videoURL: nil,
            streamingItem: streamingItem,
            silentPlay: config.silentPlay
        )
    }

    func trimEncryptedVideoStreamingItems(around currentIndex: Int) {
        guard encryptedVideoStreamingItems.isEmpty == false else {
            return
        }
        guard mediaData.indices.contains(currentIndex) else {
            closeEncryptedVideoStreamingItems()
            return
        }

        let keepRange = max(currentIndex - 1, 0)...min(currentIndex + 1, mediaData.count - 1)
        let keepKeys = Set(
            keepRange.compactMap { index -> String? in
                guard let videoModel = mediaData.value(of: index) as? EncryptedVideoMessageModel else {
                    return nil
                }
                return encryptedVideoStreamingItemCacheKey(for: videoModel)
            }
        )

        let removingKeys = encryptedVideoStreamingItems.keys.filter { keepKeys.contains($0) == false }
        for key in removingKeys {
            encryptedVideoStreamingItems[key]?.close()
            encryptedVideoStreamingItems.removeValue(forKey: key)
        }
    }

    func closeEncryptedVideoStreamingItems() {
        encryptedVideoStreamingItems.values.forEach { $0.close() }
        encryptedVideoStreamingItems.removeAll()
    }

    /// Build the AVPlayerItem for an encrypted video, reusing player resources for the same message and encryption source to avoid duplicate downloads
    private func encryptedVideoStreamingItem(for videoModel: EncryptedVideoMessageModel) -> EncryptedStreamingPlayerItem? {
        guard let cacheKey = encryptedVideoStreamingItemCacheKey(for: videoModel) else {
            return nil
        }
        if let streamingItem = encryptedVideoStreamingItems[cacheKey] {
            return streamingItem
        }

        guard let streamingItem = videoModel.buildStreamingPlayerItem() else {
            return nil
        }
        encryptedVideoStreamingItems[cacheKey] = streamingItem
        return streamingItem
    }

    private func encryptedVideoStreamingItemCacheKey(for videoModel: EncryptedVideoMessageModel) -> String? {
        guard let encryptedSource = videoModel.encryptedSource else {
            return nil
        }
        return encryptedVideoStreamingItemCacheKey(
            messageID: videoModel.messageID,
            encryptedSource: encryptedSource
        )
    }

    private func encryptedVideoStreamingItemCacheKey(
        messageID: String,
        encryptedSource: EncryptedMessageSource
    ) -> String {
        [
            messageID,
            encryptedSource.plaintext,
            encryptedSource.fileKey.base64EncodedString()
        ].joined(separator: "|")
    }
}
