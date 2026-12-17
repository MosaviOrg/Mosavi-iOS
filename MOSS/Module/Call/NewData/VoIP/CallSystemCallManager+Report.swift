//
//  CallSystemCallManager+Report.swift
//  MOSS
//

import AVFoundation
import CallKit
import UIKit

extension CallSystemCallManager {
    // MARK: - System Call Reporting

    /// Reports the same UUID immediately on every VoIP callback; business deduplication does not skip the report the system requires.
    func reportIncoming(info: PushMessageVoIPData, name: String?, completion: @escaping () -> Void) {
        // Check the UUID format before reporting, to avoid an invalid ID being passed in by a direct call.
        guard let uuid = UUID(uuidString: info.uuid) else {
            CallELog("CallSystemCallManager invalid VoIP UUID: \(info.uuid)")
            completion()
            return
        }
        let isFirstReport = calls[uuid] == nil
        if isFirstReport {
            calls[uuid] = Record()
        }
        guard let registrationID = calls[uuid]?.registrationID else {
            completion()
            return
        }
        let update = CXCallUpdate()
        update.remoteHandle = CXHandle(type: .generic, value: info.handle)
        update.localizedCallerName = name
        update.hasVideo = false
        update.supportsHolding = false
        update.supportsGrouping = false
        update.supportsUngrouping = false
        update.supportsDTMF = false
        provider.reportNewIncomingCall(with: uuid, update: update) { [weak self] error in
            Task { @MainActor [weak self] in
                if isFirstReport {
                    self?.finishReport(uuid: uuid, registrationID: registrationID, error: error)
                }
                // The PushKit completion must be called after the system finishes this report, including the duplicate UUID error.
                completion()
            }
        }
    }

    /// Reports the end; while the report has not completed, keeps the end reason to prevent a late completion from leaving a system incoming call.
    func endCall(callID: String, reason: CXCallEndedReason = .remoteEnded) {
        guard let uuid = UUID(uuidString: callID), var record = calls[uuid] else {
            return
        }
        record.answerAction?.fail()
        record.answerAction = nil
        let waiters = record.audioWaiters
        record.audioWaiters.removeAll()
        record.endReason = record.endReason ?? reason
        record.mute = MuteState()
        if record.isReporting {
            calls[uuid] = record
        } else {
            calls.removeValue(forKey: uuid)
            provider.reportCall(with: uuid, endedAt: Date(), reason: record.endReason ?? reason)
        }
        if calls.values.contains(where: { $0.isAnswered && $0.endReason == nil }) == false {
            isAudioActive = false
        }
        waiters.forEach { $0.resume(returning: false) }
    }

    /// Ends all system calls on account switch; reports that have not completed are cleaned up in the callback.
    func endAll() {
        for uuid in Array(calls.keys) {
            endCall(callID: uuid.uuidString)
        }
    }

    /// Handles the first report result; a recorded end takes effect before any answer.
    func finishReport(uuid: UUID, registrationID: UUID, error: Error?) {
        guard var record = calls[uuid], record.registrationID == registrationID else {
            if error == nil, calls[uuid] == nil {
                provider.reportCall(with: uuid, endedAt: Date(), reason: .failed)
            }
            return
        }
        record.isReporting = false
        calls[uuid] = record
        if let error {
            CallELog("CallSystemCallManager report failed: \(uuid), error: \(error)")
            endCall(callID: uuid.uuidString, reason: .failed)
            if record.endReason == nil {
                delegate?.systemCallDidFailToReport(callID: uuid.uuidString)
            }
        } else if let reason = record.endReason {
            endCall(callID: uuid.uuidString, reason: reason)
        } else if record.isAnswered {
            fulfillOrRequestAnswer(uuid: uuid)
        }
    }
}
