//
//  MomentsContentImageView+Preview.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossClientDB
import MossKit
import JXPhotoBrowser
import UIKit

extension MomentsPostMediaItem.ImageInfo: ImagePreviewItem {
    var localPathURL: URL? {
        guard let localPath = localInfo?.filePath else {
            return nil
        }
        let fullPath = FileManager.getAbsolutePath(localPath)
        return URL(fileURLWithPath: fullPath)
    }

    var localFileExists: Bool {
        guard let localPath = localPathURL?.path else {
            return false
        }
        return FileManager.default.fileExists(atPath: localPath)
    }

    var originalImageURL: URL? {
        return MomentsMediaURLBuilder.displayURL(url)
    }

    var imageCacheExists: Bool {
        guard let originalImageURL else {
            return false
        }
        return ImageTool.imageCacheExists(imageUrl: originalImageURL)
    }

    var imageCachePath: String? {
        guard let originalImageURL else {
            return nil
        }
        return ImageTool.imageCachePath(imageUrl: originalImageURL)
    }

    var thumbImageURL: URL? {
        return MomentsMediaURLBuilder.thumbnailURL(thumbnail: thumbnail, original: url)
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

    // MARK: ImagePreviewItem

    public var originalImageExist: Bool {
        return localFileExists || imageCacheExists
    }

    public var previewURL: URL? {
        if localFileExists, let localPathURL {
            return localPathURL
        } else if imageCacheExists, let originalImageURL {
            return originalImageURL
        } else {
            return thumbImageURL
        }
    }

    public var previewPlaceholder: UIImage? {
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

    public var fullImageURL: URL? {
        return MomentsMediaURLBuilder.displayURL(url)
    }

    public var fullImageCacheExists: Bool {
        imageCacheExists
    }

    public var saveImageCachePath: String? {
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

extension MomentsContentImageView {
    func presentImagePreview(at index: Int) {
        MMILog("MomentsContentImageView presentImagePreview")
        guard let imageInfo = self.imageList.value(of: index),
              let imageView = self.imageViews.value(of: index) else {
            return
        }
        switch imageView.status {
        case .loading:
            break
        case .failed:
            self.loadImage(imageView, with: imageInfo)
        case .success:
            let mediaData = self.imageList
            let browser = ImagePreviewViewController(initIndex: index, mediaData: mediaData)
            browser.setupDefaultPreviewMenu(handleQRCodeContent: { content in
                QRCodeServiceInstance()?.handleQRCodeContent(content: content)
            })
            browser.pageIndex = index
            browser.transitionAnimator = JXPhotoBrowserZoomAnimator(previousView: { [weak self] _index in
                guard let self else { return nil }
                let _imageView = self.imageViews.value(of: _index)
                if let _imageView {
                    return _imageView.msgImageView
                }
                return nil
            })
            browser.show(method: .push(inNC: navigationController()))
        }
    }
}
