//
//  CallSystemCallManager+Delegate.swift
//  MOSS
//

import AVFoundation
import CallKit
import UIKit

extension CallSystemCallManager: @preconcurrency CXProviderDelegate {
    /// On system reset, releases all Actions and audio waits, and ends the media session through the Session.
    func providerDidReset(_ provider: CXProvider) {
        let records = calls
        calls.removeAll()
        isAudioActive = false
        for (uuid, record) in records {
            record.answerAction?.fail()
            record.audioWaiters.forEach { $0.resume(returning: false) }
            delegate?.systemCallDidRequestEnd(callID: uuid.uuidString)
        }
    }

    /// Holds the answer Action until the Session's answer API call returns success, then fulfills it.
    func provider(_ provider: CXProvider, perform action: CXAnswerCallAction) {
        guard var record = calls[action.callUUID], record.endReason == nil else {
            action.fail()
            return
        }
        if record.isAnswered {
            record.requestedAnswerActionID = nil
            record.hasCompletedSystemAnswer = true
            calls[action.callUUID] = record
            action.fulfill()
            submitPendingMute(uuid: action.callUUID)
            return
        }
        guard record.answerAction == nil else {
            action.fail()
            return
        }
        record.answerAction = action
        calls[action.callUUID] = record
        if delegate?.systemCallDidRequestAnswer(callID: action.callUUID.uuidString) != true {
            endCall(callID: action.callUUID.uuidString, reason: .failed)
        }
    }

    /// A system hang-up reuses the Session's server notification and immediate leave flow.
    func provider(_ provider: CXProvider, perform action: CXEndCallAction) {
        guard let record = calls[action.callUUID], record.endReason == nil else {
            action.fulfill()
            return
        }
        delegate?.systemCallDidRequestEnd(callID: action.callUUID.uuidString)
        action.fulfill()
        endCall(callID: action.callUUID.uuidString)
    }

    /// Hands the system mute action to the media control flow of the joined call.
    func provider(_ provider: CXProvider, perform action: CXSetMutedCallAction) {
        // A late Action that has completed or timed out must not modify the current call state again.
        guard action.isComplete == false else {
            return
        }
        guard var record = calls[action.callUUID], record.endReason == nil else {
            action.fail()
            return
        }
        if record.mute.pendingAction?.uuid == action.uuid {
            performAppMute(action)
            return
        }

        // After the user mutes in the system UI, ignore old sync results and hand over to the current call.
        let previousMute = record.mute
        record.mute.desiredValue = action.isMuted
        record.mute.confirmedValue = action.isMuted
        calls[action.callUUID] = record
        guard delegate?.systemCallDidSetMuted(callID: action.callUUID.uuidString, isMuted: action.isMuted) == true else {
            if calls[action.callUUID]?.registrationID == record.registrationID {
                calls[action.callUUID]?.mute = previousMute
            }
            action.fail()
            return
        }
        action.fulfill()
    }

    /// A timed-out Action is no longer fulfilled / failed; mute clears the in-flight request, and an answer timeout ends the session.
    func provider(_ provider: CXProvider, timedOutPerforming action: CXAction) {
        guard let callAction = action as? CXCallAction, var record = calls[callAction.callUUID],
              record.endReason == nil else {
            return
        }
        if let muteAction = action as? CXSetMutedCallAction {
            guard record.mute.pendingAction?.uuid == action.uuid else {
                return
            }
            record.mute.pendingAction = nil
            calls[callAction.callUUID] = record
            CallELog("CallSystemCallManager mute action timed out: \(callAction.callUUID)")
            // The timeout callback does not retry the original target immediately; if a new target appears while waiting, keep syncing the latest selection.
            if record.mute.desiredValue != muteAction.isMuted {
                submitPendingMute(uuid: callAction.callUUID)
            }
            return
        }
        // Completed answers, old record Actions or operations other than sync no longer trigger session end.
        guard !record.hasCompletedSystemAnswer,
              record.answerAction?.uuid == action.uuid || record.requestedAnswerActionID == action.uuid else {
            return
        }
        record.answerAction = nil
        record.requestedAnswerActionID = nil
        calls[callAction.callUUID] = record
        delegate?.systemCallDidRequestEnd(callID: callAction.callUUID.uuidString)
        endCall(callID: callAction.callUUID.uuidString, reason: .failed)
    }

    /// After activation, allows a session whose HTTP answer has completed to start the Stream join.
    func provider(_ provider: CXProvider, didActivate audioSession: AVAudioSession) {
        guard calls.values.contains(where: { $0.isAnswered && $0.endReason == nil }) else {
            return
        }
        isAudioActive = true
        for uuid in Array(calls.keys) {
            guard var record = calls[uuid], record.isAnswered, record.endReason == nil else {
                continue
            }
            let waiters = record.audioWaiters
            record.audioWaiters.removeAll()
            calls[uuid] = record
            waiters.forEach { $0.resume(returning: true) }
        }
        CallDLog("CallSystemCallManager audio activated")
    }

    /// Records that system audio has been deactivated, so Stream does not rejoin the room.
    func provider(_ provider: CXProvider, didDeactivate audioSession: AVAudioSession) {
        isAudioActive = false
        CallDLog("CallSystemCallManager audio deactivated")
    }
}
