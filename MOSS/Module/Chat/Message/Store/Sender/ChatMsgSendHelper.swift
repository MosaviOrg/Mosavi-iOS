//
//  ChatMsgSendHelper.swift
//  MOSS
//

import MossClientDB
import HXPhotoPicker
import Photos
import MossKit

class ChatMsgSendHelper {

    static func compressMedia(localPath: String, localIdentifier: String?, mediaType: MessageType) async throws -> (width: Int, height: Int, path: String) {
        switch mediaType {
        case .image:
            return try await compressImage(localPath: localPath, localIdentifier: localIdentifier)
        case .video:
            return try await compressVideo(localPath: localPath, localIdentifier: localIdentifier)
        default:
            throw ChatMsgSendSerivceError.invalidMedia
        }
    }

    static func compressImage(localPath: String, localIdentifier: String?) async throws -> (width: Int, height: Int, path: String) {
        let photoAsset = try ChatMsgSendHelper.getPhotoAsset(localPath: localPath, localIdentifier: localIdentifier, mediaType: .image)
        // No need to compress if the file size is less than the threshold
        if photoAsset.fileSize < AppSettings.Chat.mediaCompressThreshold * 1000 {
            let w = Int(photoAsset.imageSize.width)
            let h = Int(photoAsset.imageSize.height)
            return (w, h, localPath)
        }
        let compression = PhotoAsset.Compression(imageCompressionQuality: 0.5)
        let compressedMedia: AssetResult = try await photoAsset.object(compression)

        let image = compressedMedia.image
        let w = Int(image.size.width)
        let h = Int(image.size.height)
        let fullPath = compressedMedia.urlReuslt.url.path
        let relativePath = FileManager.getRelativePath(fullPath)

        let r = (width: w, height: h, path: relativePath)
        return r
    }

    static func compressVideo(localPath: String, localIdentifier: String?) async throws -> (width: Int, height: Int, path: String) {
        let photoAsset = try ChatMsgSendHelper.getPhotoAsset(localPath: localPath, localIdentifier: localIdentifier, mediaType: .video)
        // No need to compress if the file size is less than the threshold
        if photoAsset.fileSize < AppSettings.Chat.mediaCompressThreshold * 1000 {
            let w = Int(photoAsset.imageSize.width)
            let h = Int(photoAsset.imageSize.height)
            return (w, h, localPath)
        }
        let compression = PhotoAsset.Compression(videoExportParameter: VideoExportParameter(preset: .highQuality, quality: 5))
        let compressedMedia: AssetURLResult = try await photoAsset.object(compression)

        let w = Int(photoAsset.imageSize.width)
        let h = Int(photoAsset.imageSize.height)
        let fullPath = compressedMedia.url.path
        let relativePath = FileManager.getRelativePath(fullPath)

        let r = (width: w, height: h, path: relativePath)
        return r
    }

    static func getPhotoAsset(localPath: String, localIdentifier: String? = nil, mediaType: MessageType) throws -> PhotoAsset {
        let localUrl = URL(fileURLWithPath: FileManager.getAbsolutePath(localPath))
        switch mediaType {
        case .image:
            let localImageAsset = LocalImageAsset(imageURL: localUrl)
            let photoAsset = PhotoAsset(localImageAsset: localImageAsset)
            return photoAsset
        case .video:
            var photoAsset: PhotoAsset
            if let localIdentifier {
                photoAsset = PhotoAsset(localIdentifier: localIdentifier)
                // Photo local resource may be deleted
                if photoAsset.phAsset == nil {
                    let localVideoAsset = LocalVideoAsset(localVideo: localUrl)
                    photoAsset = PhotoAsset(localVideoAsset: localVideoAsset)
                }
            } else {
                let localVideoAsset = LocalVideoAsset(localVideo: localUrl)
                photoAsset = PhotoAsset(localVideoAsset: localVideoAsset)
            }
            return photoAsset
        default:
            throw ChatMsgSendSerivceError.invalidMedia
        }
    }
}
