//
//  CallSessionController+EndEvent.swift
//  MOSS
//

import MossClientUI
import Foundation
import MossClientNet
import MossClientDB

/// Consumes server end states: validates version and session ownership, and routes to the failure display or passive end flow.
/// This extension only interprets end events; it is not responsible for the end-call API, media leave or final Runtime cleanup.
extension CallSessionController {
    /// Validates, by chat type, the relation of the end snapshot to the current account or current group session.
    /// Validates the snapshot's callID, group members or DM peers' pubkeys, to avoid mishandling events of other calls.
    /// A group end event can be handled as long as this device is a group member, and a DM end event as long as this device is the caller or callee.
    func isRelatedEndSnapshot(_ snapshot: CallSnapshot) -> Bool {
        switch snapshot.chatType {
        case .group:
            return snapshot.groupID == snapshot.conversationID &&
                (context?.callID == snapshot.callID ||
                 GroupMemberOpr.shared.find(groupId: snapshot.conversationID, pubkey: localPubkey) != nil)
        case .dm:
            return snapshot.callerPubkey == localPubkey || snapshot.calleePubkey == localPubkey
        default:
            return false
        }
    }

    /// Confirms the end snapshot relates to the current account, writes it to the state store by version, then advances the current Session.
    func applyEndSnapshot(_ snapshot: CallSnapshot) {
        guard isRelatedEndSnapshot(snapshot) else {
            CallELog("CallSessionController ignored end for unrelated account: \(snapshot.callID)")
            return
        }
        switch applySnapshot(snapshot) {
        case .applied:
            CallILog(
                "CallSessionController applied end: \(snapshot.callID), " +
                    "state: \(snapshot.state.rawValue), version: \(snapshot.stateVersion)"
            )
            handleEnd(snapshot)
        case .ignoredOldVersion:
            CallDLog("CallSessionController ignored old end: \(snapshot.callID), version: \(snapshot.stateVersion)")
        case .ignoredDuplicate:
            CallDLog("CallSessionController ignored duplicate end: \(snapshot.callID), version: \(snapshot.stateVersion)")
        }
    }

    /// After credentials return, checks for an end state of the same or a newer version in the cache, to avoid joining an already ended call.
    func applyStoredEndIfNeeded(credential: CallCredential) {
        guard let snapshot = stateStore.snapshot(callID: credential.callID),
              snapshot.stateVersion >= credential.stateVersion else {
            return
        }
        switch snapshot.state {
        case .answered, .missed, .rejected, .canceled, .ended, .failed:
            handleEnd(snapshot)
        default: break
        }
    }

    /// Handles the server stop-ringing or end event, without modifying Stream member records.
    func handleEnd(_ snapshot: CallSnapshot) {
        guard let current = runtime, current.context.callID == snapshot.callID, isCurrent(current) else {
            return
        }
        CallILog(
            "CallSessionController handling server end, callID: \(snapshot.callID), " +
                "state: \(snapshot.state.rawValue), version: \(snapshot.stateVersion), " +
                "phase: \(current.context.localPhase)"
        )
        if snapshot.chatType == .group {
            handleGroupEnd(snapshot, current: current)
            return
        }
        switch snapshot.state {
        case .answered:
            guard current.context.role == .callee,
                  current.context.localPhase == .incomingRinging || current.context.localPhase == .preparing else {
                return
            }
            endSystemCall(callID: snapshot.callID, reason: .answeredElsewhere)
            beginPassiveEnding(current: current)
        case .missed:
            endSystemCall(callID: snapshot.callID, reason: .unanswered)
            // A DM caller timeout uniformly keeps the failure page and Recall, with no additional unanswered Toast.
            if showOutgoingFailure(.timeout, current: current) {
                return
            }
            if current.context.role == .caller {
                MSAlert.callToastNoAnwser()
            } else {
                MSAlert.callToastMissed()
            }
            beginPassiveEnding(current: current)
        case .rejected:
            endSystemCall(callID: snapshot.callID, reason: .remoteEnded)
            // Only a DM caller not yet connected shows the "peer declined" failure page.
            if showOutgoingFailure(.declined, current: current) {
                return
            }
            beginPassiveEnding(current: current)
        case .failed:
            endSystemCall(callID: snapshot.callID, reason: .failed)
            // A server failure terminal state uses the generic failure text, and a connected session is still handled as a normal end.
            if showOutgoingFailure(.generic, current: current) {
                return
            }
            beginPassiveEnding(current: current)
        case .canceled, .ended:
            endSystemCall(callID: snapshot.callID, reason: .remoteEnded)
            beginPassiveEnding(current: current)
        default: break
        }
    }
}
