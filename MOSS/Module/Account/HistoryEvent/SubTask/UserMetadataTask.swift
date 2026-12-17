//
//  UserMetadataTask.swift
//  MOSS
//

import MossClientNet
import MossClientCore
import MossClientDB
import MossClientRelay
import Foundation
import SDWebImage
import MossNostrKit

// Fetch the user's metadata
class UserMetadataTask: HistoryEventTaskProtocol {
    static var alreadyFetched: Bool = false

    var pubkey: String

    required init(keyPair: KeyPair) {
        self.pubkey = keyPair.publicKeyHex
    }

    func runTask() async -> HistoryEventTaskResult {
        do {
            let data = try await exec()
            return .fetchSucceed(data)
        } catch {
            MSLogger.error("UserMetadataTask failed: \(error)")
            return .fetchFailed(error)
        }
    }

    func exec() async throws -> UserMetadata {
        let getProfile = GetProfile(mode: .api)
        if let data = try await getProfile.getAsync(pubkey: pubkey) {
            UserMetadataOpr.shared.updateMetadataIntoDb(pubkey: pubkey, metadata: data, isNotify: false)
            return data
        } else {
            let userEntity = UserMetadataOpr.shared.updateMetadataIntoDb(pubkey: pubkey, metadata: nil, isNotify: false)
            var userMetadata = UserMetadata(
                name: userEntity?.name,
                about: userEntity?.about,
                pictureURL: userEntity?.pictureURL,
                website: userEntity?.website,
                bannerPictureURL: userEntity?.bannerPictureURL,
                nostrAddress: nil,
                displayName: userEntity?.displayName,
                deleted: userEntity?.deleted)
            userMetadata.pubkey = pubkey
            userMetadata.createdAt = Int64(Date().currentTimestamp)
            return userMetadata
        }
    }

    func finish() {
        // do nothing
    }

    private func requestUserAvatar(url: URL?) {
        guard let url else {
            return
        }
        ImageTool.loadWebImage(imageUrl: url)
        ImageTool.loadWebImage(imageUrl: url)
    }
}
