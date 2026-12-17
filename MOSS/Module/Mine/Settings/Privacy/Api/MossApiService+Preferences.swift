//
//  MossApiService+Preferences.swift
//  MOSS
//

import MossClientNet

extension MossApiService {
    /// Fetches my preferences
    func getMyPreferences() async throws -> UserPreferencesResponseData {
        let api = MossPreferencesApi(type: .getMyPreferences)
        return try await fetchData(api)
    }

    /// Updates my preferences
    func updateMyPreferences(params: UserPreferencesUpdateParams) async throws {
        let api = MossPreferencesApi(type: .updateMyPreferences(params: params))
        try await execute(api)
    }
}
