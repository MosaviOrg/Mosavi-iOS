//
//  MessageImageModel.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossClientDB
import UIKit
import MossKit

class MessageImageModel: MessageModel {

    var imgWidth: CGFloat = 0
    var imgHeight: CGFloat = 0

    // MARK: - Image

    /// Local file absolute path url
    var localPathURL: URL?

    var localFileExists: Bool {
        guard let localPath = localPathURL?.path else {
            return false
        }
        return FileManager.default.fileExists(atPath: localPath)
    }

    // MARK: Web image

    private var imageURL: URL?

    var originalImageURL: URL? {
        return imageURL
    }

    var imageCachePath: String? {
        guard let originalImageURL else {
            return nil
        }
        return ImageTool.imageCachePath(imageUrl: originalImageURL)
    }

    var imageCacheExists: Bool {
        guard let originalImageURL else {
            return false
        }
        return ImageTool.imageCacheExists(imageUrl: originalImageURL)
    }

    // MARK: Thumb

    var thumbImageURL: URL? {
        return imageURL
    }

    var thumbCachePath: String? {
        guard let thumbImageURL else {
            return nil
        }
        return ImageTool.imageCachePath(imageUrl: thumbImageURL)
    }

    var thumbCacheExists: Bool {
        guard let thumbImageURL else {
            return false
        }
        return ImageTool.imageCacheExists(imageUrl: thumbImageURL)
    }

    // MARK: - override
    override var quoteText: String {
        let prefix = super.quoteText
        return prefix + "[\("message_tag_photo".localized)]"
    }

    override var cellQuoteText: String {
        return super.cellQuoteText
    }

    override func updateWithEntity(entity: MessageEntity) {
        super.updateWithEntity(entity: entity)
        if let extra = entity.extra {
            // localPath is relative path
            if let relativePath = extra.media?.localPath {
                let absolutePath = FileManager.getAbsolutePath(relativePath)
                if !absolutePath.isEmpty {
                    localPathURL = URL(fileURLWithPath: absolutePath)
                }
            }
        }
        imgWidth = CGFloat(entity.dim?.width ?? 0)
        imgHeight = CGFloat(entity.dim?.height ?? 0)
        if sendStatus == .success {
            // http url
            imageURL = URL(string: entity.plaintext)
        }
    }

    let IMG_MAX_WH = SCREEN_WIDTH * 0.36
    let IMG_MIN_WH = 50.0
    override func calculateLayout() {
        super.calculateLayout()
        if imgWidth > 0 && imgHeight > 0 {
            var height = IMG_MAX_WH, width = IMG_MAX_WH
            let whScale = (CGFloat)(imgWidth) / (CGFloat)(imgHeight)
            if whScale > (31.0 / 4.0) {
                // Aspect ratio greater than 31/4: very wide image, fixed height
                height = IMG_MIN_WH
                width = CGFloat(min(Int(IMG_MAX_WH), Int(height * whScale)))
            } else if whScale < (4.0 / 31.0) {
                // Aspect ratio less than 4/31: very tall image, fixed width
                width = IMG_MIN_WH
                height = CGFloat(min(Int(IMG_MAX_WH), Int(width / whScale)))
            } else if whScale > 1 {
                // Width greater than height
                width = IMG_MAX_WH
                height = max(CGFloat(Int(width / whScale)), IMG_MIN_WH)
            } else {
                // Height greater than width
                height = IMG_MAX_WH
                width = max(CGFloat(Int(height * whScale)), IMG_MIN_WH)
            }
            layoutModel.containerSize = .init(width: ceil(width), height: ceil(height))
        } else {
            layoutModel.containerSize = .init(width: IMG_MAX_WH, height: IMG_MAX_WH)
        }
    }

    override var debugDescription: String {
        var result = ""
        result += "localPathURL: \(localPathURL?.absoluteString ?? "")\n"
        result += "originalImageURL: \(originalImageURL?.absoluteString ?? "")\n"
        result += "thumbImageURL: \(thumbImageURL?.absoluteString ?? "")\n"
        result += super.debugDescription
        return result
    }
}

extension MessageImageModel: ImagePreviewItem {
    var originalImageExist: Bool {
        return localFileExists || imageCacheExists
    }

    var previewURL: URL? {
        if localFileExists, let localPathURL {
            return localPathURL
        } else if imageCacheExists, let originalImageURL {
            return originalImageURL
        } else {
            return thumbImageURL
        }
    }

    var previewPlaceholder: UIImage? {
        if localFileExists, let localPathURL {
            return UIImage(contentsOfFile: localPathURL.path)
        } else if imageCacheExists, let imageCachePath {
            return UIImage(contentsOfFile: imageCachePath)
        } else if thumbCacheExists, let thumbCachePath {
            return UIImage(contentsOfFile: thumbCachePath)
        } else {
            return nil
        }
    }

    var fullImageURL: URL? { originalImageURL }

    var fullImageCacheExists: Bool { imageCacheExists }

    var saveImageCachePath: String? {
        if localFileExists, let localPathURL {
            return localPathURL.path
        } else if imageCacheExists, let imageCachePath {
            return imageCachePath
        } else if thumbCacheExists, let thumbCachePath {
            return thumbCachePath
        } else {
            return nil
        }
    }
}
