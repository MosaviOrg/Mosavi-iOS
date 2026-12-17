//
//  MomentsPublishTask+Service.swift
//  MOSS
//

import MossClientDB
import Foundation

extension MomentsPublishTask {
    struct Services {
        let store: MomentsPublishStore
        let compressor: MomentsMediaCompressor
        let uploader: MomentsMediaUploader
        let api: MomentsPublisherAPI
        let maxConcurrentUpload: Int
        init(store: MomentsPublishStore,
             compressor: MomentsMediaCompressor,
             uploader: MomentsMediaUploader,
             api: MomentsPublisherAPI,
             maxConcurrentUpload: Int = 3) {
            self.store = store
            self.compressor = compressor
            self.uploader = uploader
            self.api = api
            self.maxConcurrentUpload = maxConcurrentUpload
        }
    }
}

/// Store access is recommended to be implemented as an `actor` to ensure isolation.
protocol MomentsPublishStore {
    func markStart(_ entity: LocalPostEntity) async
    func markStatus(_ entity: LocalPostEntity, status: Int) async
    func markError(_ entity: LocalPostEntity, message: String?) async
    /// Returns the updated entity after persisting compression result.
    func updateMediaAfterCompress(entity: LocalPostEntity, index: Int, newPath: String) async -> LocalPostEntity
    /// Returns the updated entity after persisting upload result.
    func updateMediaAfterUpload(entity: LocalPostEntity, index: Int, remoteURL: URL, thumbnailURL: URL?) async -> LocalPostEntity
    /// Returns the publishd post after publish finished
    func markPublished(_ entity: LocalPostEntity, post: MomentsPost) async
}

protocol MomentsMediaCompressor {
    func compressImage(at path: String) async throws -> String   // returns local compressed path
    func compressVideo(at path: String) async throws -> String
}

protocol MomentsMediaUploader {
    func uploadImage(at path: String) async throws -> MomentsMediaUploadResult
    func uploadVideo(at path: String) async throws -> MomentsMediaUploadResult
}

protocol MomentsPublisherAPI {
    func publish(text: String?, mediaList: [MomentsPostMediaItem]) async throws -> MomentsPost
}

/// Result of uploading Moments post media. Image thumbnails and video covers are both filled into thumbnail.
struct MomentsMediaUploadResult {
    let url: URL
    let thumbnail: URL?
}
