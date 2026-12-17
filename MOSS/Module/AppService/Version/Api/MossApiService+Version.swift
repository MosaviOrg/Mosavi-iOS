//
//  MossApiService+Version.swift
//  MOSS
//

import MossClientNet

extension MossApiService {
    func getVersion(lang: String) async throws -> VersionUpgradeData? {
        let api = MossVersionApi(type: .getVersion(lang: lang))
        do {
            let data: VersionUpgradeData? = try await fetchData(api)
            return data
        } catch {
            if case ApiServiceError.emptyResponseData = error {
                // Handle empty response data
                return nil
            }
            throw error
        }
    }
}
