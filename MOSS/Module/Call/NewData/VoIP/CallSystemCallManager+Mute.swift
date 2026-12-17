//
//  CallSystemCallManager+Mute.swift
//  MOSS
//

import AVFoundation
import CallKit
import UIKit

extension CallSystemCallManager {
    // MARK: - Mute Sync

    /// Saves the App's current mute selection; after answering completes it is submitted serially, syncing only the latest target.
    func setMuted(callID: String, isMuted: Bool) {
        guard let uuid = UUID(uuidString: callID), var record = calls[uuid], record.endReason == nil else {
            return
        }
        record.mute.desiredValue = isMuted
        calls[uuid] = record
        submitPendingMute(uuid: uuid)
    }

    /// Skips the confirmed value, and submits the latest mute target only after the previous transaction ends.
    func submitPendingMute(uuid: UUID) {
        guard
            // The call may already be cleaned up when the async callback returns; confirm the record still exists, to avoid operating on an invalid call.
            var record = calls[uuid],
            // A call that ended during reporting still keeps its record temporarily; it must be excluded, to avoid submitting a mute transaction after ending.
            record.endReason == nil,
            // Before the first report completes, CallKit has not yet accepted this UUID, so submitting a mute transaction now would fail.
            record.isReporting == false,
            // Before the system answer Action completes, the call is not yet in a controllable phase, so mute state cannot be synced.
            record.hasCompletedSystemAnswer,
            // Submitting in parallel would interleave an old Action with the latest target, so the previous transaction must finish first.
            record.mute.pendingAction == nil,
            // When the target value has not changed, there is no need to trigger a CallKit Action again, avoiding duplicate transactions and callbacks.
            record.mute.desiredValue != record.mute.confirmedValue
        else {
            return
        }

        let target = record.mute.desiredValue
        let action = CXSetMutedCallAction(call: uuid, muted: target)
        let actionID = action.uuid
        let registrationID = record.registrationID
        record.mute.pendingAction = action
        calls[uuid] = record
        callController.request(CXTransaction(action: action)) { [weak self] error in
            Task { @MainActor [weak self] in
                self?.finishMuteSubmission(uuid: uuid, registrationID: registrationID, actionID: actionID, error: error)
            }
        }
    }

    /// After a successful submit, waits for the Provider to execute; on failure, keeps syncing only if the target has changed in the meantime.
    func finishMuteSubmission(uuid: UUID, registrationID: UUID, actionID: UUID, error: Error?) {
        guard var record = calls[uuid], record.registrationID == registrationID, record.endReason == nil,
              let pendingAction = record.mute.pendingAction, pendingAction.uuid == actionID else {
            return
        }
        guard let error else {
            return
        }
        record.mute.pendingAction = nil
        calls[uuid] = record
        CallELog("CallSystemCallManager mute transaction failed: \(uuid), error: \(error)")
        // A failure callback does not retry the original target immediately; if a new target appears while waiting, keep syncing the latest selection.
        if record.mute.desiredValue != pendingAction.isMuted {
            submitPendingMute(uuid: uuid)
        }
    }

    /// The App sync callback only confirms the system state; an Action replaced by a new target must not write back the old value.
    func performAppMute(_ action: CXSetMutedCallAction) {
        guard var record = calls[action.callUUID], record.endReason == nil,
              record.mute.pendingAction?.uuid == action.uuid else {
            action.fail()
            return
        }
        let isCurrent = action.isMuted == record.mute.desiredValue
        record.mute.pendingAction = nil
        if isCurrent {
            record.mute.confirmedValue = action.isMuted
        }
        calls[action.callUUID] = record
        if isCurrent {
            action.fulfill()
        } else {
            action.fail()
        }
        submitPendingMute(uuid: action.callUUID)
    }
}
