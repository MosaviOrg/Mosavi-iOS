//
//  MossCallApi.swift
//  MOSS
//

import MossClientNet
import Moya

/// Call service HTTP Target.
final class MossCallApi: MossApiTarget, LoggingTargetType {
    /// Call APIs supported at the current stage.
    enum APIType {
        case create(params: CreateCallParams)
        case accept(callID: String)
        case end(callID: String)
        case invite(callID: String, params: InviteCallParams)
        case reportJoined(callID: String)
        case active
    }

    /// API type of the current Target.
    let type: APIType

    /// Enables common network logging; actual output is controlled by the project environment configuration.
    var shouldLogging: Bool { true }

    /// Creates a call API Target of the specified type.
    init(type: APIType) {
        self.type = type
    }

    override var path: String {
        // Creating a Stream call uses the unified service path.
        let callsPath = "/chat-callsvc-stream/api/v1/calls"
        switch type {
        case .create:
            return callsPath
        case .accept(let callID):
            return "\(callsPath)/\(callID)/accept"
        case .end(let callID):
            return "\(callsPath)/\(callID)/end"
        case .invite(let callID, _):
            return "\(callsPath)/\(callID)/invite"
        case .reportJoined(let callID):
            return "\(callsPath)/\(callID)/joined-hint"
        case .active:
            return "\(callsPath)/active"
        }
    }

    override var method: Moya.Method {
        switch type {
        case .active:
            return .get
        case .create, .accept, .end, .invite, .reportJoined:
            return .post
        }
    }

    override var task: Moya.Task {
        switch type {
        case .create(let params):
            return .requestJSONEncodable(params)
        case .invite(_, let params):
            return .requestJSONEncodable(params)
        case .accept, .end, .reportJoined:
            return .requestJSONEncodable(CallEmptyRequest())
        case .active:
            return .requestPlain
        }
    }
}
