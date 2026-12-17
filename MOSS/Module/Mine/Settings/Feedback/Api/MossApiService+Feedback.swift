//
//  MossApiService+Feedback.swift
//  MOSS
//

import MossClientNet

extension MossApiService {
    func feedback(params: FeedbackParams) async throws {
        let api = MossFeedbackApi(type: .feedback(params: params))
        try await execute(api)
    }

    func submitSpamContact(pubkey: String) async throws {
        let api = MossFeedbackApi(type: .submitSpamReport(reportId: pubkey, reportType: "contact"))
        try await execute(api)
    }

    func submitSpamGroup(groupId: String) async throws {
        let api = MossFeedbackApi(type: .submitSpamReport(reportId: groupId, reportType: "group"))
        try await execute(api)
    }

    func submitSpamChannel(channelId: String) async throws {
        let api = MossFeedbackApi(type: .submitSpamReport(reportId: channelId, reportType: "channel"))
        try await execute(api)
    }

    func submitSpamMoment(postID: String) async throws {
        let api = MossFeedbackApi(type: .submitSpamReport(reportId: postID, reportType: "moment"))
        try await execute(api)
    }
}
