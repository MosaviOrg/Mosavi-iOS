//
//  MomentsPublishTask.swift
//  MOSS
//

import MossClientDB
import Foundation
import MossKit

final class MomentsPublishTask: AsyncOperation, @unchecked Sendable {

    typealias CompletionHandler = (LocalPostEntity, Result<MomentsPost, Error>) -> Void

    private(set) var entity: LocalPostEntity
    let services: Services
    let onCompletion: CompletionHandler?

    deinit {
        let localEntityId = entity.localPostID
        MMILog("MomentsPublishTask deinit for \(localEntityId)")
    }

    init(entity: LocalPostEntity,
         services: Services,
         onCompletion: CompletionHandler? = nil) {
        self.entity = entity
        self.services = services
        self.onCompletion = onCompletion
        super.init()
        qualityOfService = .userInitiated
    }

    private var worker: Task<Void, Never>?
    override func main() {
        worker = Task { [weak self] in
            defer {
                self?.worker = nil
            }
            guard let self else { return }
            do {
                await services.store.markStatus(entity, status: 0) // starting
                await services.store.markStart(entity)
                try Task.checkCancellation()

                await services.store.markStatus(entity, status: 1) // compressing
                try Task.checkCancellation()
                try await compressAll()

                await services.store.markStatus(entity, status: 2) // uploading
                try Task.checkCancellation()
                try await uploadAll()

                await services.store.markStatus(entity, status: 3) // publishing
                try Task.checkCancellation()
                let post = try await services.api.publish(text: entity.content, mediaList: entity.mediaList)

                await services.store.markStatus(entity, status: 4) // succeeded
                await services.store.markPublished(entity, post: post)
                onCompletion?(entity, .success(post))
                finish()
            } catch is CancellationError {
                await services.store.markStatus(entity, status: 5)
                let error = MomentsPublishError.taskCancelled
                await services.store.markError(entity, message: error.localizedDescription)
                onCompletion?(entity, .failure(error))
                finish()
            } catch {
                await services.store.markStatus(entity, status: 5)
                await services.store.markError(entity, message: String(describing: error))
                onCompletion?(entity, .failure(error))
                finish()
            }
        }
    }

    override func cancel() {
        super.cancel()
        worker?.cancel() // cancel the Swift concurrency task and its child tasks
    }

    // MARK: - Steps
    private func compressAll() async throws {
        guard !isCancelled else { throw CancellationError() }
        for (idx, item) in entity.mediaList.enumerated() {
            try Task.checkCancellation()
            switch item {
            case .image(var info):
                guard let filePath = info.localInfo?.filePath else {
                    throw MomentsPublishError.compressFileEmpty
                }
                let out = try await services.compressor.compressImage(at: filePath)
                info.localInfo?.filePath = out
                self.entity = await services.store.updateMediaAfterCompress(
                    entity: self.entity,
                    index: idx,
                    newPath: out
                )
            case .video(var info):
                guard let filePath = info.localInfo?.filePath else {
                    throw MomentsPublishError.compressFileEmpty
                }
                let out = try await services.compressor.compressVideo(at: filePath)
                info.localInfo?.filePath = out
                self.entity = await services.store.updateMediaAfterCompress(
                    entity: self.entity,
                    index: idx,
                    newPath: out
                )
            case .unknown:
                continue // Ignore unknown types
            }
        }
    }

    private func uploadAll() async throws {
        guard !isCancelled else { throw CancellationError() }

        // Pre-filter: only upload indices of image / video (filter out unknown)
        let snapshot = self.entity // Read-only snapshot, to avoid accidentally using self.entity inside closures
        let workIndices: [Int] = snapshot.mediaList.enumerated().compactMap { idx, item in
            switch item {
            case .image, .video: return idx
            case .unknown: return nil
            }
        }
        if workIndices.isEmpty { return } // Nothing to upload (text only or all unknown)

        struct UploadResult {
            let index: Int
            let url: URL
            let thumbnail: URL?
        }

        try await withThrowingTaskGroup(of: UploadResult.self) { group in
            var nextSubmit = 0

            func submit(_ workPos: Int) {
                let i = workIndices[workPos]
                group.addTask { [services, snapshot] in
                    try Task.checkCancellation()
                    let item = snapshot.mediaList[i]
                    switch item {
                    case .image(let info):
                        if let infoURL = info.url, let thumbnail = info.thumbnail {
                            // Already uploaded; return directly
                            return UploadResult(index: i, url: infoURL, thumbnail: thumbnail)
                        }
                        guard let filePath = info.localInfo?.filePath else {
                            throw MomentsPublishError.uploadFileEmpty
                        }
                        let result = try await services.uploader.uploadImage(at: filePath)
                        return UploadResult(index: i, url: result.url, thumbnail: result.thumbnail)
                    case .video(let info):
                        if let infoURL = info.url, let thumbnail = info.thumbnail {
                            // Already uploaded; return directly
                            return UploadResult(index: i, url: infoURL, thumbnail: thumbnail)
                        }
                        guard let filePath = info.localInfo?.filePath else {
                            throw MomentsPublishError.uploadFileEmpty
                        }
                        let result = try await services.uploader.uploadVideo(at: filePath)
                        return UploadResult(index: i, url: result.url, thumbnail: result.thumbnail)
                    case .unknown:
                        throw MomentsPublishError.unsupportedMedia
                    }
                }
            }

            // Submit the first batch first (throttling)
            let limit = min(services.maxConcurrentUpload, workIndices.count)
            while nextSubmit < limit {
                submit(nextSubmit)
                nextSubmit += 1
            }

            // Consume one, add one, until finished
            while let result = try await group.next() {
                // Persist serially (never concurrent with other writes to self.entity)
                self.entity = await services.store.updateMediaAfterUpload(
                    entity: self.entity,
                    index: result.index,
                    remoteURL: result.url,
                    thumbnailURL: result.thumbnail
                )

                if nextSubmit < workIndices.count {
                    submit(nextSubmit)
                    nextSubmit += 1
                }
            }
        }
    }
}
