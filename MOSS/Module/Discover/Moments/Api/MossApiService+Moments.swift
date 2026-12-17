//
//  MossApiService+Moments.swift
//  MOSS
//

import MossClientNet

import MossNostrKit

extension MossApiService {
    /// Publish a Moments post
    func publishPost(event: NostrEvent) async throws -> MomentsPost {
        let params = MomentsEventParams(event: event)
        let api = MossMomentsApi(type: .publishPost(params: params))
        let data: MomentsPost = try await fetchData(api)
        return data
    }

    /// Delete a Moments post
    func deleteMomentPost(postID: String) async throws {
        let api = MossMomentsApi(type: .deletePost(postID: postID))
        return try await execute(api)
    }

    /// Square post list
    func squarePostList(cursor: String = "", direction: MomentsListDirection = .refresh, limit: Int = 20) async throws -> MomentsSquareResponse {
        let params = MomentsListParams(cursor: cursor, direction: direction, limit: limit)
        let api = MossMomentsApi(type: .squarePostList(params: params))
        let data: MomentsSquareResponse = try await fetchData(api)
        return data
    }

    /// A user's Moments post list
    func userPostList(pubkey: String, cursor: String = "", direction: MomentsListDirection, limit: Int = 20) async throws -> MomentsSquareResponse {
        let params = MomentsListParams(cursor: cursor, direction: direction, limit: limit)
        let api = MossMomentsApi(type: .userPostList(pubkey: pubkey, params: params))
        let data: MomentsSquareResponse = try await fetchData(api)
        return data
    }

    /// Get the Moments privacy settings of the given Pubkey
    func getPrivacySettings(pubkey: String) async throws -> MomentsPrivacySettings {
        let api = MossMomentsApi(type: .privacySettings(pubkey: pubkey))
        let data: MomentsPrivacySettings = try await fetchData(api)
        return data
    }

    /// Update the current user's Moments privacy settings
    func updatePrivacySettings(
        momentsBackgroundUrl: URL? = nil,
        defaultFriendsViewScopeDays: Int? = nil,
        strangersCanViewLastTen: Bool? = nil
    ) async throws {
        let params = MomentsPrivacySettingsParams(
            momentsBackgroundUrl: momentsBackgroundUrl,
            defaultFriendsViewScopeDays: defaultFriendsViewScopeDays,
            strangersCanViewLastTen: strangersCanViewLastTen
        )
        let api = MossMomentsApi(type: .updatePrivacySettings(params: params))
        return try await execute(api)
    }

    /// Get the detail of the given post
    func fetchPostDetail(postID: String) async throws -> MomentsPost {
        let api = MossMomentsApi(type: .postDetail(postID: postID))
        let data: MomentsPost = try await fetchData(api)
        return data
    }

    /// Get the Moments preview of the given user (only the latest few posts)
    func fetchMomentsPreview(pubkey: String) async throws -> MomentsPreviewResponse {
        let api = MossMomentsApi(type: .momentsPreview(pubkey: pubkey))
        let response: MomentsPreviewResponse = try await fetchData(api)
        return response
    }
}
