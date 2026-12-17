//
//  MossApiService+Call.swift
//  MOSS
//

import MossClientNet

extension MossApiService {
    /// Creates a call and returns one-time join credentials.
    func createCall(params: CreateCallParams) async throws -> CallCredential {
        let api = MossCallApi(type: .create(params: params))
        let data: CallCredential = try await fetchData(api)
        return data
    }

    /// Answers a 1v1 call or joins a group call.
    func acceptCall(callID: String) async throws -> CallCredential {
        let api = MossCallApi(type: .accept(callID: callID))
        let data: CallCredential = try await fetchData(api)
        return data
    }

    /// Asks the server to end the call or decline the invitation.
    func endCall(callID: String) async throws {
        let api = MossCallApi(type: .end(callID: callID))
        try await execute(api)
    }

    /// Invites group members, and returns the busy members who could not be invited this time.
    func inviteMembers(callID: String, params: InviteCallParams) async throws -> CallGroupInviteResult {
        let api = MossCallApi(type: .invite(callID: callID, params: params))
        let data: CallGroupInviteResult = try await fetchData(api)
        return data
    }

    /// After Stream join succeeds, asks the server to verify the in-room state.
    func reportJoined(callID: String) async throws -> CallJoinedHint {
        let api = MossCallApi(type: .reportJoined(callID: callID))
        let data: CallJoinedHint = try await fetchData(api)
        return data
    }

    /// Queries the current account's active calls.
    func activeCalls() async throws -> [CallSnapshot] {
        let api = MossCallApi(type: .active)
        let data: CallActiveCallsData = try await fetchData(api)
        return data.calls
    }
}
