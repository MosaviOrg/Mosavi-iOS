//
//  CallSystemCallManager+Audio.swift
//  MOSS
//

import AVFoundation
import CallKit
import UIKit

extension CallSystemCallManager {
    // MARK: - Answer and Audio

    /// Completes the system answer once the answer API succeeds; when the App has already answered first, submits the system answer transaction afterwards.
    func completeAnswer(callID: String) {
        guard let uuid = UUID(uuidString: callID), var record = calls[uuid], record.endReason == nil else {
            return
        }
        guard record.isAnswered == false else {
            return
        }
        do {
            // Audio activation is handled by CallKit; Stream starts join only after didActivate.
            try AVAudioSession.sharedInstance().setCategory(.playAndRecord, mode: .voiceChat, options: [.allowBluetoothHFP, .allowBluetoothA2DP])
        } catch {
            CallELog("CallSystemCallManager audio configuration failed: \(error)")
            delegate?.systemCallDidRequestEnd(callID: callID)
            return
        }
        record.isAnswered = true
        calls[uuid] = record
        fulfillOrRequestAnswer(uuid: uuid)
    }

    /// Submit the answer transaction only after the first report succeeds, to avoid the request failing when CallKit has not yet registered the UUID.
    func fulfillOrRequestAnswer(uuid: UUID) {
        guard var record = calls[uuid], record.isReporting == false,
              record.isAnswered, record.endReason == nil else {
            return
        }
        let action = record.answerAction
        record.answerAction = nil
        if let action {
            record.hasCompletedSystemAnswer = true
            calls[uuid] = record
            action.fulfill()
            submitPendingMute(uuid: uuid)
        } else {
            guard record.hasCompletedSystemAnswer == false,
                  record.requestedAnswerActionID == nil else {
                return
            }
            let registrationID = record.registrationID
            let action = CXAnswerCallAction(call: uuid)
            record.requestedAnswerActionID = action.uuid
            calls[uuid] = record
            let transaction = CXTransaction(action: action)
            callController.request(transaction) { [weak self] error in
                guard let error else {
                    return
                }
                Task { @MainActor [weak self] in
                    guard self?.calls[uuid]?.registrationID == registrationID else {
                        return
                    }
                    CallELog("CallSystemCallManager answer transaction failed: \(error)")
                    self?.delegate?.systemCallDidRequestEnd(callID: uuid.uuidString)
                }
            }
        }
    }

    /// Waits for CallKit to activate audio; ending, reset and the join Deadline release the wait.
    func waitForAudioActivation(callID: String) async -> Bool {
        guard let uuid = UUID(uuidString: callID), let record = calls[uuid],
              record.endReason == nil, record.isAnswered else {
            return false
        }
        if isAudioActive {
            return true
        }
        return await withCheckedContinuation { continuation in
            calls[uuid]?.audioWaiters.append(continuation)
        }
    }
}
