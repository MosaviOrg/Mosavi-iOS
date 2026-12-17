//
//  MessageVideoModel.swift
//  MOSS
//

import MossClientNet
import MossClientDB
import UIKit
import SDWebImage
import MossKit
import AVFoundation

protocol MessageVideoModelDelegate: AnyObject {
    /// Get video cover from AVAsset completion
    /// - User ``videoCoverCachePathURL`` get cover cache path
    func getVideoCoverCompletion(model: MessageVideoModel)
}

class MessageVideoModel: MessageModel {

    weak var videoDelegate: MessageVideoModelDelegate?

    /// Http url
    private var videoURL: URL?

    /// Remote video URL; encrypted video subclasses return nil.
    var remoteVideoURL: URL? {
        videoURL
    }

    /// Video cover URL
    private var coverURL: URL?
    /// Cover display URL; encrypted video subclasses return the local decrypted cache URL.
    var coverDisplayURL: URL? {
        coverURL
    }

    /// Local video file path
    var localPathURL: URL?

    var localFileExists: Bool {
        guard let localPath = localPathURL?.path else {
            return false
        }
        return FileManager.default.fileExists(atPath: localPath)
    }

    var videoWidth: CGFloat = 0
    var videoHeight: CGFloat = 0

    var videoDuration: TimeInterval = 0
    var videoDurationText: String {
        let time = TimeInterval(ceil(videoDuration / 1000.0))
        return time.formattedDurationString
    }

    // MARK: Cover

    /// Video cover cache exist or not
    var videoCoverCacheExists: Bool {
        return VideoTool.videoCoverCacheExists(localPathURL: localPathURL, videoURL: remoteVideoURL)
    }

    /// video cover cache path url
    var videoCoverCachePathURL: URL? {
        return VideoTool.videoCoverCachePathURL(localPathURL: localPathURL, videoURL: remoteVideoURL)
    }

    func fetchVideoThumbnail() {
        VideoTool.fetchVideoCover(localPathURL: localPathURL, videoURL: remoteVideoURL) { [weak self] image in
            guard let self else { return }
            guard image != nil else { return }
            videoDelegate?.getVideoCoverCompletion(model: self)
        }
    }

    // MARK: override
    override var quoteText: String {
        let prefix = super.quoteText
        return prefix + "[\("message_tag_video".localized)]"
    }

    override var cellQuoteText: String {
        return super.cellQuoteText
    }

    override func updateWithEntity(entity: MessageEntity) {
        super.updateWithEntity(entity: entity)

        if let extra = entity.extra {
            if let relativePath = extra.media?.localPath {
                let absolutePath = FileManager.getAbsolutePath(relativePath)
                if !absolutePath.isEmpty {
                    localPathURL = URL(fileURLWithPath: absolutePath)
                }
            }
        }
        if let tagExtra = entity.tagExtra {
            if let cover = tagExtra.cover {
                coverURL = URL(string: cover)
            }
        }
        videoWidth = CGFloat(entity.dim?.width ?? 0)
        videoHeight = CGFloat(entity.dim?.height ?? 0)
        videoDuration = TimeInterval(entity.duration ?? 0)
        if sendStatus == .success {
            // http url
            videoURL = URL(string: entity.plaintext)
        }
    }

    let VIDEO_MAX_WH = SCREEN_WIDTH * 0.36
    let VIDEO_MIN_WH = 50.0
    override func calculateLayout() {
        super.calculateLayout()
        guard videoWidth > 0 && videoHeight > 0 else {
            layoutModel.containerSize = .init(width: VIDEO_MAX_WH, height: VIDEO_MAX_WH)
            return
        }
        var height = VIDEO_MAX_WH, width = VIDEO_MAX_WH
        let whScale = (CGFloat)(videoWidth) / (CGFloat)(videoHeight)
        if whScale > (31.0 / 4.0) {
            // Aspect ratio greater than 31/4: very wide image, fixed height
            height = VIDEO_MIN_WH
            width = CGFloat(min(Int(VIDEO_MAX_WH), Int(height * whScale)))
        } else if whScale < (4.0 / 31.0) {
            // Aspect ratio less than 4/31: very tall image, fixed width
            width = VIDEO_MIN_WH
            height = CGFloat(min(Int(VIDEO_MAX_WH), Int(width / whScale)))
        } else if whScale > 1 {
            // Width greater than height
            width = VIDEO_MAX_WH
            height = max(CGFloat(Int(width / whScale)), VIDEO_MIN_WH)
        } else {
            // Height greater than width
            height = VIDEO_MAX_WH
            width = max(CGFloat(Int(height * whScale)), VIDEO_MIN_WH)
        }
        layoutModel.containerSize = .init(width: ceil(width), height: ceil(height))
    }

    override var debugDescription: String {
        var result = ""
        result += "videoWidth: \(videoWidth) videoHeight: \(videoHeight) videoDuration: \(videoDuration)\n"
        result += "localPathURL: \(localPathURL?.absoluteString ?? "")\n"
        result += "coverURL: \(coverURL?.absoluteString ?? "")\n"
        result += "remoteVideoURL: \(remoteVideoURL?.absoluteString ?? "")\n"
        result += super.debugDescription
        return result
    }
}
