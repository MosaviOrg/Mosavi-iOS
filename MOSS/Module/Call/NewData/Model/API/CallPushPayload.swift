//
//  CallPushPayload.swift
//  MOSS
//

import Foundation

/// Parses the call snapshot from the Push; the chat type follows the snapshot.
struct CallPushPayload {
    /// The full call snapshot in extra.
    let snapshot: CallSnapshot

    /// Parses the system incoming call identifier independently and validates the UUID, so the system incoming call can still be reported promptly when the business snapshot is invalid.
    static func decodeVoIPData(from payload: [AnyHashable: Any]) throws -> PushMessageVoIPData {
        guard let string = payload["voipData"] as? String else {
            throw DecodingError.dataCorrupted(.init(codingPath: [], debugDescription: "Missing voipData string"))
        }
        // The public model keeps the string UUID and the caller pubkey handle; the system identifier must be convertible to a UUID.
        let info = try JSONDecoder().decode(PushMessageVoIPData.self, from: Data(string.utf8))
        guard UUID(uuidString: info.uuid) != nil else {
            throw DecodingError.dataCorrupted(.init(codingPath: [], debugDescription: "Invalid voipData UUID"))
        }
        return info
    }

    /// Decodes the extra business snapshot and compares by UUID to ensure callId matches regardless of letter case.
    init(dictionary: [AnyHashable: Any], info: PushMessageVoIPData) throws {
        guard let string = dictionary["extra"] as? String else {
            throw DecodingError.dataCorrupted(.init(codingPath: [], debugDescription: "Missing call extra string"))
        }
        snapshot = try JSONDecoder().decode(CallSnapshot.self, from: Data(string.utf8))
        guard let uuid = UUID(uuidString: info.uuid),
              let callUUID = UUID(uuidString: snapshot.callID),
              callUUID == uuid else {
            throw DecodingError.dataCorrupted(.init(codingPath: [], debugDescription: "Mismatched call UUID"))
        }
    }
}
