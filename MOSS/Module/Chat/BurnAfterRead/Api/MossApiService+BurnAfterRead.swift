//
//  MossApiService+BurnAfterRead.swift
//  MOSS
//

import MossClientNet

import MossClientDB
import MossNostrKit

extension MossApiService {
    /// Submits a burn-after-reading message to the server after it is read
    func readBARMessages(params: [BurnAfterReadParameters]) async throws -> [BurnAfterReadResponseData] {
        let api = MossBurnAfterReadApi(type: .readBARMessages(params: params))
        let data: BurnAfterReadResponse = try await fetchData(api)
        return data.results ?? []
    }

    /// Used for DM settings; pubkeyA and pubkeyB are the public keys of both parties
    func updateBARSettings(pubkeyA: String, pubkeyB: String, ttl: Int) async throws {
        let identifier = NostrUtils.sortedJoinedHash([pubkeyA, pubkeyB])
        try await updateBARSettings(type: .dm, identifier: identifier, ttl: ttl)
    }

    /// After burn-after-reading is set, submits the result to the server, which uses it when sending voice call messages
    func updateBARSettings(type: ChatType, identifier: String, ttl: Int) async throws {
        let params = BARSettingsParameters(chatId: identifier, type: type.desc, ttlSecs: ttl)
        let api = MossBurnAfterReadApi(type: .updateBARSettings(params: params))
        try await execute(api)
    }

    /// Queries the burn-after-reading message status
    func queryBARStatus(eventIds: [String]) async throws -> [BurnAfterReadResponseData] {
        let api = MossBurnAfterReadApi(type: .queryBARStatus(params: eventIds))
        let data: BurnAfterReadResponse = try await fetchData(api)
        return data.results ?? []
    }
}
