//
//  NewCallService+Push.swift
//  MOSS
//

import Foundation

extension NewCallService {
    /// PushKit-specific entry: reports and handles the system call using the account Controller created when the service was initialized.
    func receiveVoIPPush(dictionaryPayload: [AnyHashable: Any], completion: @escaping () -> Void) {
        guard let sessionController else {
            completion()
            return
        }

        let info: PushMessageVoIPData
        do {
            info = try CallPushPayload.decodeVoIPData(from: dictionaryPayload)
        } catch {
            CallELog("NewCallService invalid VoIP envelope: \(error)")
            sessionController.reportInvalidVoIPPush(completion: completion)
            return
        }

        let payload = try? CallPushPayload(dictionary: dictionaryPayload, info: info)
        sessionController.handleVoIPPush(
            info: info,
            snapshot: payload?.snapshot,
            pushGroupName: dictionaryPayload["groupName"] as? String,
            completion: completion
        )
    }

    /// A normal Push is handled as incoming or cancel, reusing the WebSocket handling method.
    func handleCallPush(_ dictionary: [AnyHashable: Any]) {
        do {
            let info = try CallPushPayload.decodeVoIPData(from: dictionary)
            let payload = try CallPushPayload(dictionary: dictionary, info: info)
            switch info.type {
            case .INITIATED:
                sessionController?.applyIncomingSnapshot(payload.snapshot)
            case .CANCEL:
                sessionController?.applyEndSnapshot(payload.snapshot)
            }
        } catch {
            CallELog("NewCallService failed to decode call push: \(error)")
        }
    }
}
