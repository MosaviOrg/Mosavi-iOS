//
//  MomentsContentVideoView+Preview.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossClientDB
import JXPhotoBrowser
import MossKit

extension MomentsPostMediaItem.VideoInfo: VideoPreviewItem {

    /// Video cover cache exist or not
    var videoCoverCacheExists: Bool {
        return VideoTool.videoCoverCacheExists(localPathURL: localPathURL, videoURL: videoPlayURL)
    }

    /// video cover cache path url
    var videoCoverCachePathURL: URL? {
        return VideoTool.videoCoverCachePathURL(localPathURL: localPathURL, videoURL: videoPlayURL)
    }

    var coverDisplayURL: URL? {
        return MomentsMediaURLBuilder.videoCoverURL(thumbnail: thumbnail, cover: cover)
    }

    // MARK: VideoPreviewItem

    public var previewCoverURL: URL? {
        if videoCoverCacheExists, let videoCoverCachePathURL {
            return videoCoverCachePathURL
        } else {
            return coverDisplayURL
        }
    }

    public var previewPlaceholder: UIImage? {
        if videoCoverCacheExists, let videoCoverCachePathURL {
            return UIImage(contentsOfFile: videoCoverCachePathURL.path)
        } else {
            return nil
        }
    }

    public var localFileExists: Bool {
        guard let localPath = localPathURL?.path else {
            return false
        }
        return FileManager.default.fileExists(atPath: localPath)
    }

    public var localPathURL: URL? {
        guard let filePath = localInfo?.filePath else {
            return nil
        }
        let fullPath = FileManager.getAbsolutePath(filePath)
        return URL(fileURLWithPath: fullPath)
    }

    public var videoPlayURL: URL? {
        return MomentsMediaURLBuilder.displayURL(url)
    }

    public var videoSize: CGSize {
        return CGSize(width: width, height: height)
    }
}

extension MomentsContentVideoView {
    @objc func presentVideoPreview() {
        MMILog("MomentsContentVideoView presentVideoPreview")
        guard let videoInfo else {
            return
        }
        let mediaList: [VideoPreviewItem] = [videoInfo]
        let browser = VideoPreviewViewController(initIndex: 0, mediaData: mediaList)
        browser.pageIndex = 0
        browser.transitionAnimator = JXPhotoBrowserZoomAnimator(previousView: { [weak self] _ in
            guard let self else { return nil }
            return coverImageView
        })
        browser.show(method: .push(inNC: navigationController()))
    }
}
