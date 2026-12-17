//
//  MomentsPublishStoreActor.swift
//  MOSS
//

import MossClientDB

actor MomentsPublishStoreActor: MomentsPublishStore {

    deinit {
        MMILog("MomentsPublishStoreActor deinit")
    }

    private let postOpr = PostOpr.shared
    private var cache: [String: LocalPostEntity] = [:]
    private var publishedCache: [String: String] = [:] // localPostID -> postID

    // MARK: - MomentsPublishStore

    func markStart(_ entity: LocalPostEntity) async {
        NotificationCenter.default.post(name: .momentsLocalPostDidUpdate, object: entity.localPostID)
        MMILog("Publish store mark start for \(entity.localPostID)")
    }

    func markStatus(_ entity: LocalPostEntity, status: Int) async {
        let e = entity
        e.status = status
        e.updatedAt = Int64(Date().timeIntervalSince1970)
        cache[e.localPostID] = e
        try? postOpr.updateLocalPost(e)
        MMILog("Publish store updated status for \(e.localPostID) to \(status)")
    }

    func markError(_ entity: LocalPostEntity, message: String?) async {
        let e = entity
        e.lastError = message
        e.updatedAt = Int64(Date().timeIntervalSince1970)
        cache[e.localPostID] = e
        try? postOpr.updateLocalPost(e)
        NotificationCenter.default.post(name: .momentsLocalPostDidUpdate, object: entity.localPostID)
        MMILog("Publish store marked error for \(e.localPostID): \(message ?? "unknown error")")
    }

    func updateMediaAfterCompress(entity: LocalPostEntity, index: Int, newPath: String) async -> LocalPostEntity {
        let e = entity
        guard index < e.mediaList.count else { return e }
        switch e.mediaList[index] {
        case .image(var info):
            info.localInfo?.filePath = newPath
            e.mediaList[index] = .image(info)
        case .video(var info):
            info.localInfo?.filePath = newPath
            e.mediaList[index] = .video(info)
        case .unknown:
            break // Ignore unknown types
        }
        e.updatedAt = Int64(Date().timeIntervalSince1970)
        cache[e.localPostID] = e
        try? postOpr.updateLocalPost(e)
        return e
    }

    func updateMediaAfterUpload(entity: LocalPostEntity, index: Int, remoteURL: URL, thumbnailURL: URL?) async -> LocalPostEntity {
        let e = entity
        guard index < e.mediaList.count else { return e }
        switch e.mediaList[index] {
        case .image(var info):
            info.url = remoteURL
            info.thumbnail = thumbnailURL
            e.mediaList[index] = .image(info)
        case .video(var info):
            info.url = remoteURL
            info.thumbnail = thumbnailURL
            e.mediaList[index] = .video(info)
        case .unknown:
            break // Ignore unknown types
        }
        e.updatedAt = Int64(Date().timeIntervalSince1970)
        cache[e.localPostID] = e
        try? postOpr.updateLocalPost(e)
        return e
    }

    func markPublished(_ entity: LocalPostEntity, post: MomentsPost) async {
        let e = entity
        cache[e.localPostID] = nil
        try? postOpr.deleteLocalPost(e.localPostID)
        // Convert MomentsPost to PostEntity and insert it into the database
        let postEntity = post.transformToPostEntity()
        try? postOpr.insert(postEntity)
        publishedCache[e.localPostID] = postEntity.postId
        let userInfo = [
            MomentsLocalPostUserInfoKey.localPostID: e.localPostID,
            MomentsLocalPostUserInfoKey.postID: postEntity.postId
        ]
        NotificationCenter.default.post(name: .momentsLocalPostDidPublish, object: e.localPostID, userInfo: userInfo)
        MMILog("Publish store marked published for \(e.localPostID) and inserted post \(postEntity.postId)")
    }
}
