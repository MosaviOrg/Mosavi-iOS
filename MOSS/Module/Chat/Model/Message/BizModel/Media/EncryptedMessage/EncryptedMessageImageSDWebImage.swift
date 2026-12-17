//
//  EncryptedMessageImageSDWebImage.swift
//  MOSS
//

import Foundation
import MossClientCore
import MossClientNet
import MossKit
import SDWebImage

/// Based on the message encryption source, downloads ciphertext via SDWebImage, decrypts the plaintext and writes it to the image cache.
enum EncryptedMessageImageSDWebImage {
    private static let thumbnailPixelSize = CGSize(width: 320, height: 320)

    static func remoteURL(source: EncryptedMessageSource, thumbnail: Bool) -> URL? {
        guard let path = source.imagePath(thumbnail: thumbnail) else {
            return nil
        }
        return EncryptedMediaPathBuilder.downloadURL(from: path)
    }

    /// Builds the SDWebImage context needed for encrypted image download and caching.
    /// - Parameters:
    ///   - source: encrypted media source, providing the image path, thumbnail path and decryption key.
    ///   - thumbnail: whether to use the thumbnail resource path and thumbnail cache key.
    ///   - usesThumbnailPixelSize: whether to decode the thumbnail resource at a fixed pixel size. Must be off for the preview page, so thumbnails are not decoded at low resolution.
    static func context(
        source: EncryptedMessageSource,
        thumbnail: Bool,
        usesThumbnailPixelSize: Bool = true
    ) -> [SDWebImageContextOption: Any]? {
        guard let cacheKey = cacheKey(source: source, thumbnail: thumbnail) else {
            return nil
        }
        let fileKey = source.fileKey
        let decryptor = SDWebImageDownloaderDecryptor { data, _ in
            do {
                return try FileChunkDecryptor().decryptData(data, fileKey: fileKey)
            } catch {
                MSLogger.error("Encrypted image decrypt failed: \(error)", category: .network)
                return nil
            }
        }
        let cacheKeyFilter = SDWebImageCacheKeyFilter { _ in
            return cacheKey
        }
        var ctx: [SDWebImageContextOption: Any] = [
            .downloadDecryptor: decryptor,
            .cacheKeyFilter: cacheKeyFilter
        ]
        if thumbnail && usesThumbnailPixelSize {
            ctx[.imageThumbnailPixelSize] = Self.thumbnailPixelSize
        }
        return ctx
    }

    static func cachePath(source: EncryptedMessageSource, thumbnail: Bool) -> String? {
        guard let cacheKey = cacheKey(source: source, thumbnail: thumbnail) else {
            return nil
        }
        return SDImageCache.shared.cachePath(forKey: cacheKey)
    }

    static func cacheURL(source: EncryptedMessageSource, thumbnail: Bool) -> URL? {
        guard let path = cachePath(source: source, thumbnail: thumbnail),
              FileManager.default.fileExists(atPath: path) else {
            return nil
        }
        return URL(fileURLWithPath: path)
    }

    static func cacheExists(source: EncryptedMessageSource, thumbnail: Bool) -> Bool {
        guard let cacheKey = cacheKey(source: source, thumbnail: thumbnail) else {
            return false
        }
        return SDImageCache.shared.diskImageDataExists(withKey: cacheKey)
    }

    /// cacheKey must include the file extension; otherwise the cached file loses its extension and saving to the photo album fails.
    static func cacheKey(source: EncryptedMessageSource, thumbnail: Bool) -> String? {
        guard let path = source.imagePath(thumbnail: thumbnail) else {
            return nil
        }
        return "encrypted-image-\(path)"
    }

    static func loadImage(
        source: EncryptedMessageSource,
        thumbnail: Bool
    ) async throws -> URL {
        guard let url = remoteURL(source: source, thumbnail: thumbnail),
              let context = context(source: source, thumbnail: thumbnail) else {
            throw EncryptedMessageError.invalidPath
        }

        return try await withCheckedThrowingContinuation { continuation in
            var didResume = false
            SDWebImageManager.shared.loadImage(
                with: url,
                options: [.retryFailed, .waitStoreCache],
                context: context,
                progress: nil
            ) { image, _, error, _, finished, _ in
                guard finished, !didResume else {
                    return
                }
                didResume = true
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                guard image != nil,
                      let cacheURL = Self.cacheURL(source: source, thumbnail: thumbnail) else {
                    continuation.resume(throwing: EncryptedMessageError.invalidPath)
                    return
                }
                continuation.resume(returning: cacheURL)
            }
        }
    }
}
