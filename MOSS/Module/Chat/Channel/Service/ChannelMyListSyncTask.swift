//
//  ChannelMyListSyncTask.swift
//  MOSS
//

import MossClientNet

import MossClientDB
import Foundation
import MossNostrKit

/// Sync the "My Channels" list with the given user key; suitable for sync scenarios before and after service initialization.
final class ChannelMyListSyncTask {
    let apiService: MossApiService
    let dbCoordinator: ChannelDBCoordinator

    init(keyPair: KeyPair) {
        self.apiService = MossApiService(keyPair: keyPair)
        self.dbCoordinator = ChannelDBCoordinator(keyPair: keyPair)
    }

    func execute() async throws {
        let since: Int64 = SettingsOpr.shared.findByName(name: .sinceOfMyChannelList) ?? 0
        var page = 1
        var latestUpdatedAt: Int64 = 0

        while true {
            let params = ChannelMyListRequestParams(
                since: since,
                page: page
            )
            let response = try await apiService.listMyChannels(params: params)
            try dbCoordinator.upsertMyChannelList(response)

            if let maxUpdatedAt = response.maxUpdatedAt {
                // Take the maximum update time of the channel list data across all page responses as the next sync `since`.
                latestUpdatedAt = max(latestUpdatedAt, maxUpdatedAt)
            }

            guard response.hasMore else {
                break
            }
            page += 1
        }

        if latestUpdatedAt > 0 {
            try SettingsOpr.shared.upsert(name: .sinceOfMyChannelList, value: latestUpdatedAt)
        }
    }
}
