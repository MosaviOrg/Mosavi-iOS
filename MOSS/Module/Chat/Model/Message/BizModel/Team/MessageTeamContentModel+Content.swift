//
//  MessageTeamContentModel+Content.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import UIKit

extension MessageTeamContentModel {
    protocol Content {
        var contentID: String { get set }
    }

    struct Text: Content {
        var contentID: String = ""
        let attrText: AttributedString
        /// layout rect for this text
        var rect: CGRect = .zero
    }

    struct Image: Content {
        var contentID: String = ""
        let url: URL
        let width: CGFloat
        let height: CGFloat
        /// layout rect for this image
        var rect: CGRect = .zero

        var originalImageURL: URL? {
            return url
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

        var thumbImageURL: URL? {
            return url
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
    }
}

extension MessageTeamContentModel.Image: ImagePreviewItem {
    var originalImageExist: Bool { imageCacheExists }

    var previewURL: URL? {
        if imageCacheExists, let originalImageURL {
            return originalImageURL
        } else {
            return thumbImageURL
        }
    }

    var previewPlaceholder: UIImage? {
        if imageCacheExists, let imageCachePath {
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
        if imageCacheExists, let imageCachePath {
            return imageCachePath
        } else if thumbCacheExists, let thumbCachePath {
            return thumbCachePath
        } else {
            return nil
        }
    }
}
