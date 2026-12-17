//
//  MossApiService+Profile.swift
//  MOSS
//

import MossClientNet

extension MossApiService {
    /// Create user
    func createMyProfile(params: UserProfileRequestParams) async throws {
        let api = MossProfileApi(type: .createMyProfile(params: params))
        try await execute(api)
    }

    /// Update user info
    func updateMyProfile(params: UserProfileRequestParams) async throws {
        let api = MossProfileApi(type: .updateMyProfile(params: params))
        try await execute(api)
    }
}
