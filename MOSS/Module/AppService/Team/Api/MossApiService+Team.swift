//
//  MossApiService+Team.swift
//  MOSS
//

import MossClientNet

extension MossApiService {
    /// Fetches team account info
    func getTeamInfo() async throws -> TeamInfo {
        let api = MossTeamApi(type: .getTeamInfo)
        let data: TeamInfo = try await fetchData(api)
        return data
    }

    /// Fetches conversation messages
    /// - Parameters:
    ///   - since: message seq
    ///   - order: desc or asc
    func getSessionMessages(sessionId: String, since: Int? = nil, limit: Int = 20, order: ApiServiceOrder = .desc) async throws -> SessionMessagesData {
        let api = MossTeamApi(type: .getSessionMessages(sessionId: sessionId, since: since, limit: limit, order: order))
        let data: SessionMessagesData = try await fetchData(api)
        return data
    }
}
