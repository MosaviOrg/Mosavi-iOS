//
//  MossApiService+Push.swift
//  MOSS
//

import MossClientNet

extension MossApiService {
    func upsertTokens(params: UpsertUserProfileParams) async throws {
        let api = MossPushApi(type: .upsertUserProfile(params: params))
        try await execute(api)
    }

    func deleteTokens(params: DeleteTokenParams) async throws {
        let api = MossPushApi(type: .deleteToken(params: params))
        try await execute(api)
    }

    func upsertMute(params: PushMuteParams) async throws {
        let api = MossPushApi(type: .upsertMute(params: params))
        try await execute(api)
    }

    func pushNotification(params: PushMessageParams) async throws {
        let api = MossPushApi(type: .pushMessage(params: params))
        try await execute(api)
    }
}
