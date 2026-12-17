//
//  MossApiService+Terminate.swift
//  MOSS
//

import MossClientNet

import MossClientRelay

extension MossApiService {
    func terminate() async throws {
        let deleteEvent = try DeleteAccount.generateEvent(keyPair: keyPair)
        let params = MossTerminateApi.TerminateParams(event: deleteEvent)
        let api = MossTerminateApi(apiType: .terminate(params: params))
        return try await execute(api)
    }
}
