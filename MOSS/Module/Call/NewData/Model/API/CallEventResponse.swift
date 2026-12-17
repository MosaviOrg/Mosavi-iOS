//
//  CallEventResponse.swift
//  MOSS
//

import Foundation

/// Server call event parsed by cmd.
enum CallEventResponse: Decodable {
    /// An online callee receives the full incoming call snapshot.
    case incoming(snapshot: CallSnapshot, occurredAt: Int64, endReason: String?)
    /// State snapshot used to stop ringing or end the local call.
    case end(snapshot: CallSnapshot, occurredAt: Int64, endReason: String?)
    /// Member snapshot for the group banner; its version is recorded separately and does not trigger an incoming call.
    case groupBanner(snapshot: CallSnapshot, occurredAt: Int64, endReason: String?)
    /// Standalone busy text event; prompts on every receipt.
    case toast(payload: CallToastPayload, occurredAt: Int64, endReason: String?)
    /// Call command not yet supported.
    case unknown(command: String, occurredAt: Int64)

    /// End prompt attached to a supported command, shown in one place by the delegate business entry point.
    var endReason: String? {
        switch self {
        case .incoming(_, _, let endReason),
             .end(_, _, let endReason),
             .groupBanner(_, _, let endReason),
             .toast(_, _, let endReason):
            return endReason
        case .unknown:
            return nil
        }
    }

    /// Command and data fields of the call event.
    private enum CodingKeys: String, CodingKey {
        case cmd
        case occurredAt
        case data
    }

    /// Common fields that any call WebSocket event may carry in data.
    private struct CommonData: Decodable {
        /// Server end reason to show to the user as-is.
        let endReason: String?
    }

    /// Call commands whose parsing is supported at the current stage.
    private enum Command: String {
        case incoming = "call.incoming"
        case end = "call.end"
        case groupBanner = "call.group.banner"
        case toast = "call.toast"
    }

    /// Parses the corresponding event data according to cmd.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let commandRawValue = try container.decode(String.self, forKey: .cmd)
        // The server uses a 13-digit millisecond timestamp to record the transaction commit time of this version's event.
        let occurredAt = try container.decode(Int64.self, forKey: .occurredAt)
        guard let command = Command(rawValue: commandRawValue) else {
            self = .unknown(command: commandRawValue, occurredAt: occurredAt)
            return
        }
        // Supported commands parse endReason in one place, outside their own business decoding.
        // If data has no such field it stays nil and does not affect business decoding of older events.
        let commonData = try? container.decode(CommonData.self, forKey: .data)
        let endReason = commonData?.endReason

        // The prompt text is parsed separately; other events share CallSnapshot.
        switch command {
        case .incoming:
            self = .incoming(
                snapshot: try container.decode(CallSnapshot.self, forKey: .data),
                occurredAt: occurredAt,
                endReason: endReason
            )
        case .end:
            self = .end(
                snapshot: try container.decode(CallSnapshot.self, forKey: .data),
                occurredAt: occurredAt,
                endReason: endReason
            )
        case .groupBanner:
            self = .groupBanner(
                snapshot: try container.decode(CallSnapshot.self, forKey: .data),
                occurredAt: occurredAt,
                endReason: endReason
            )
        case .toast:
            self = .toast(
                payload: try container.decode(CallToastPayload.self, forKey: .data),
                occurredAt: occurredAt,
                endReason: endReason
            )
        }
    }
}
