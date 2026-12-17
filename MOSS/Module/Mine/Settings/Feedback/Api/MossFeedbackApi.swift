//
//  MossFeedbackApi.swift
//  MOSS
//

import MossClientNet
import Moya

class MossFeedbackApi: EncryptedMossApiTarget {
    enum ApiType {
        case feedback(params: FeedbackParams)
        case submitSpamReport(reportId: String, reportType: String)
    }

    let type: ApiType

    init(type: ApiType) {
        self.type = type
    }

    override var path: String {
        switch type {
        case .feedback:
            return "/api/v1/feedback"
        case .submitSpamReport:
            return "/api/v1/submitSpamReport"
        }
    }

    override var method: Moya.Method {
        switch type {
        case .feedback:
            return .post
        case .submitSpamReport:
            return .post
        }
    }

    override var task: Moya.Task {
        switch type {
        case .feedback(let params):
            return .requestJSONEncodable(params)
        case .submitSpamReport(let reportId, let reportType):
            let parameters: [String: String] = [
                "report_id": reportId,
                "type": reportType
            ]
            return .requestJSONEncodable(parameters)
        }
    }
}
