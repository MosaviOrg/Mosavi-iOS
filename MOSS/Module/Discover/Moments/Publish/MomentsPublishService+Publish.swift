//
//  MomentsPublishService+Publish.swift
//  MOSS
//

import MossClientDB
import MossClientNet
import Foundation
import MossNostrKit
import MossKit

extension MomentsPublishService {

    var postOpr: PostOpr { PostOpr.shared }

    private var publishTaskServices: MomentsPublishTask.Services {
        return MomentsPublishTask.Services(store: publishStore,
                                           compressor: self,
                                           uploader: self,
                                           api: self,
                                           maxConcurrentUpload: 1)
    }

    func checkPublishable() -> Bool {
        let localPostList = postOpr.localPostList()
        let limit = AppSettings.Moments.limitOfLocalPosts
        if localPostList.count >= limit {
            MMILog("MomentsPublishService checkPublishable reach limit of local posts: \(limit)")
            return false
        }
        return true
    }

    func pulish(draft: MomentsDraftModel) {
        let localPost = draft.transformLocalPost(keyPair: keyPair)
        MMILog("MomentsPublishService publish with local post: \(localPost.localPostID)")

        // Insert local post into database
        do {
            try postOpr.insertLocalPost(localPost)
        } catch {
            MMELog("MomentsPublishService failed to insert local post into database: \(error)")
            return
        }

        // Notify that a new local post has been created
        NotificationCenter.default.post(name: .momentsLocalPostDidCreate, object: localPost.localPostID)

        // enqueue the new local post into publish queue
        publishQueue.enqueue(entity: localPost, services: publishTaskServices)
    }

    func retryPublish(localPostID: String) {
        MMILog("MomentsPublishService retry publish for local post ID: \(localPostID)")
        let result = publishQueue.retryTask(for: localPostID)
        if result {
            // The task exists in the queue and the retry succeeded
            MMILog("MomentsPublishService successfully retried publish for local post ID: \(localPostID)")
            NotificationCenter.default.post(name: .momentsLocalPostDidUpdate, object: localPostID)
            return
        }

        // The task exists in the queue but the retry failed (e.g. in progress or queued)
        let isInQueue = publishQueue.isTaskInQueue(for: localPostID)
        if isInQueue {
            MMILog("MomentsPublishService publish task is already in queue for local post ID: \(localPostID)")
            return
        }

        // The task does not exist in the queue; re-enqueue it
        if let localPost = postOpr.findLocalPost(localPostID: localPostID) {
            MMILog("MomentsPublishService retry publish failed, re-enqueue local post: \(localPost.localPostID)")
            publishQueue.enqueue(entity: localPost, services: publishTaskServices)
        } else {
            MMELog("MomentsPublishService retry publish failed, local post not found: \(localPostID)")
        }
    }

    func deleteLocalPost(localPostID: String) {
        MMILog("MomentsPublishService delete local post ID: \(localPostID)")
        let result = publishQueue.cancelTask(for: localPostID)
        if result {
            MMILog("MomentsPublishService successfully cancelled publish task for local post ID: \(localPostID)")
        } else {
            MMILog("MomentsPublishService no active publish task to cancel for local post ID: \(localPostID)")
        }
        do {
            try postOpr.deleteLocalPost(localPostID)
            MMILog("MomentsPublishService successfully deleted local post from database: \(localPostID)")
            NotificationCenter.default.post(name: .momentsLocalPostDidDelete, object: localPostID)
        } catch {
            MMELog("MomentsPublishService failed to delete local post from database: \(error)")
        }
    }
}

extension MomentsPublishService: MomentsMediaCompressor {
    func compressImage(at path: String) async throws -> String {
        return path
    }

    func compressVideo(at path: String) async throws -> String {
        return path
    }
}

extension MomentsPublishService: MomentsMediaUploader {
    func uploadImage(at path: String) async throws -> MomentsMediaUploadResult {
        MMILog("Upload image at path: \(path)")
        let fullPath = FileManager.getAbsolutePath(path)
        let fileURL = URL(fileURLWithPath: fullPath)
        let result = try await uploadPlainBundle(
            fileURL: fileURL,
            executionKind: .imageBundle
        )
        MMILog("Upload image success url: \(result.url), thumbnail: \(String(describing: result.thumbnail))")
        return result
    }

    func uploadVideo(at path: String) async throws -> MomentsMediaUploadResult {
        MMILog("Upload video at path: \(path)")
        let fullPath = FileManager.getAbsolutePath(path)
        let fileURL = URL(fileURLWithPath: fullPath)
        let result = try await uploadPlainBundle(
            fileURL: fileURL,
            executionKind: .videoBundle
        )
        MMILog("Upload video success url: \(result.url), thumbnail: \(String(describing: result.thumbnail))")
        return result
    }

    private func uploadPlainBundle(
        fileURL: URL,
        executionKind: FileUploadExecutionKind
    ) async throws -> MomentsMediaUploadResult {
        // Published Moments media stores the path returned by S3; the resource domain is joined at display time.
        let uploadResult = try await FileUploadService.shared.upload(
            fileURL: fileURL,
            executionKind: executionKind,
            encryption: .plain
        )

        guard let url = URL(string: uploadResult.downloadPath) else {
            throw FileUploadError.missingResponseData
        }
        // GIFs have no thumbnail; videos and images both do
        var thumbnailURL: URL?
        if let thumbnailPath = uploadResult.thumbnailDownloadPath {
            thumbnailURL = URL(string: thumbnailPath)
        }

        return MomentsMediaUploadResult(url: url, thumbnail: thumbnailURL)
    }
}

extension MomentsPublishService: MomentsPublisherAPI, MomentsEventBuilder {

    func publish(text: String?,
                 mediaList: [MomentsPostMediaItem]) async throws -> MomentsPost {
        MMILog("Moments Publish text length: \(text?.count ?? 0), mediaList count: \(mediaList.count)")
        let textContent = text ?? ""
        let newMediaList = mediaList.map { item in
            var _item = item
            switch item {
            case .image(var info):
                info.localInfo = nil
                _item = .image(info)
            case .video(var info):
                info.localInfo = nil
                info.cover = nil
                _item = .video(info)
            case .unknown:
                break
            }
            return _item
        }
        let event = try buildPostEvent(keyPair: keyPair, textContent: textContent, mediaList: newMediaList)
        let result = try await apiService.publishPost(event: event)
        MMILog("Moments Publish success result: \(result)")
        return result
    }
}
