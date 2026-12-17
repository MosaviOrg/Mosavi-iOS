//
//  MomentsDraftModel.swift
//  MOSS
//

import MossClientDB
import HXPhotoPicker
import Photos
import MossNostrKit
import MossKit

struct MomentsDraftModel: Codable {
    /// Equal to ``PhotoAsset.MediaType``
    enum MediaType: Int, Codable {
        case photo = 0
        case video = 1
    }

    struct Media: Codable {
        let type: MediaType
        let localIdentifier: String?
        /// path is relative of app sandbox directory
        let localPath: String?
        let size: CGSize
    }
    let content: String?
    let mediaList: [Media]

    init(content: String?, mediaList: [Media] = []) {
        self.content = content
        self.mediaList = mediaList
    }
}

extension MomentsDraftModel {
    func transformLocalPost(keyPair: KeyPair) -> LocalPostEntity {
        let localPostID = LocalPostEntity.generateLocalPostID
        let createdAt = Int64(Date().currentTimeMillis)
        let content = self.content ?? ""

        var mediaList: [MomentsPostMediaItem] = []
        for media in self.mediaList {
            if let localIdentifier = media.localIdentifier, let filePath = media.localPath {
                let localInfo = MomentsPostMediaItem.LocalInfo(
                    localIdentifier: localIdentifier,
                    filePath: filePath
                )
                let item: MomentsPostMediaItem
                switch media.type {
                case .photo:
                    let imageInfo = MomentsPostMediaItem.ImageInfo(
                        width: Int(media.size.width),
                        height: Int(media.size.height),
                        localInfo: localInfo
                    )
                    item = MomentsPostMediaItem.image(imageInfo)
                case .video:
                    let videoInfo = MomentsPostMediaItem.VideoInfo(
                        width: Int(media.size.width),
                        height: Int(media.size.height),
                        duration: 0,
                        localInfo: localInfo
                    )
                    item  = MomentsPostMediaItem.video(videoInfo)
                }
                mediaList.append(item)
            }
        }
        let localPost = LocalPostEntity(
            localPostID: localPostID,
            pubkey: keyPair.publicKeyHex,
            createdAt: createdAt,
            content: content,
            mediaList: mediaList
        )
        return localPost
    }
}
