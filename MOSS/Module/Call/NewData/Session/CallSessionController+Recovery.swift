//
//  CallSessionController+Recovery.swift
//  MOSS
//

import Foundation

extension CallSessionController {
    /// Requests and recovers the current account's active calls; the response is no longer applied after the account context is invalidated or the task is cancelled.
    func recoverActiveCalls() async {
        do {
            let snapshots = try await apiService.activeCalls()
            guard isAccountContextActive, Task.isCancelled == false else {
                // After an account switch or task cancellation, do not apply the recovery result, to avoid an old snapshot overwriting a new call.
                return
            }
            applyRecoverySnapshots(snapshots)
        } catch {
            CallELog("CallSessionController failed to fetch active calls error: \(error)")
        }
    }

    /// Completes recovery cache reconciliation first, then applies snapshots one by one, and finally publishes the final group presentation data only once.
    private func applyRecoverySnapshots(_ snapshots: [CallSnapshot]) {
        // The recovery process has no await, so realtime events on the MainActor are not inserted during the batch application.
        // Notifications triggered during this period by group snapshots, the Session or Stream reconciliation are all deferred to the defer for unified handling.
        isApplyingRecoverySnapshots = true
        defer {
            isApplyingRecoverySnapshots = false
            publishGroupPresentationIfChanged()
        }

        // The active-calls API returns the full active set of the current account; remove the caches not returned first, to avoid an old callID of the same group blocking new snapshot writes.
        let activeCallIDs = Set(snapshots.map(\.callID))
        stateStore.reconcileActiveCalls(activeCallIDs)

        for snapshot in snapshots {
            switch snapshot.chatType {
            case .group:
                // A group banner can exist independently of the local session; after restoring the presentation, then judge whether the incoming call needs to be restored.
                handleGroupRecoverySnapshot(snapshot)
            case .dm:
                handleDMRecoverySnapshot(snapshot)
            default:
                break
            }
        }
    }

    /// Confirms it is a DM call of this account, then restores the incoming call or refreshes the current members by version.
    private func handleDMRecoverySnapshot(_ snapshot: CallSnapshot) {
        guard snapshot.callerPubkey == localPubkey || snapshot.calleePubkey == localPubkey else {
            CallELog("CallSessionController ignored recovery for unrelated account: \(snapshot.callID)")
            return
        }
        switch stateStore.apply(snapshot) {
        case .applied:
            CallILog("CallSessionController applied recovery: \(snapshot.callID), state: \(snapshot.state.rawValue), version: \(snapshot.stateVersion)")
            switch snapshot.state {
            case .ringing:
                // Only restore incoming calls where this account is the callee, and do not redial from a snapshot.
                if snapshot.calleePubkey == localPubkey {
                    handleIncoming(snapshot)
                }
            case .creating, .callerJoining, .answered, .active, .emptyGrace,
                 .rejected, .canceled, .missed, .failed, .ended, .connected:
                CallDLog("CallSessionController ignored unsupported recovery state: \(snapshot.state.rawValue)")
            }
        case .ignoredOldVersion:
            CallDLog("CallSessionController ignored old recovery: \(snapshot.callID), version: \(snapshot.stateVersion)")
        case .ignoredDuplicate:
            CallDLog("CallSessionController ignored duplicate recovery: \(snapshot.callID), version: \(snapshot.stateVersion)")
        }
    }

    /// Updates the group banner first, then restores the incoming call or refreshes members by call version.
    private func handleGroupRecoverySnapshot(_ snapshot: CallSnapshot) {
        guard isValidGroupSnapshot(snapshot),
              snapshot.state == .active || snapshot.state == .emptyGrace else {
            return
        }
        // Check the version of the list separately, to avoid missing a list update after HTTP has recorded the version.
        updateGroupPresentation(snapshot)
        switch stateStore.apply(snapshot) {
        case .applied:
            recoverGroupSnapshot(snapshot)
            CallILog("CallSessionController applied group recovery: \(snapshot.callID), version: \(snapshot.stateVersion)")
        case .ignoredOldVersion, .ignoredDuplicate:
            CallDLog("CallSessionController ignored old or duplicate group recovery: \(snapshot.callID)")
        }
    }

    /// Refreshes the current in-room members, without rejoining, reporting joined or timing.
    func reconcileConnectedCall(_ snapshot: CallSnapshot) {
        guard let current = runtime, current.context.callID == snapshot.callID,
              isCurrent(current), current.media.isJoined,
              current.context.localPhase.allowsMediaControl else {
            return
        }
        current.media.refreshJoinedParticipants()
        refreshPresentation(current)
        if isCurrent(current) {
            publishGroupPresentationIfChanged()
        }
    }

    /// Only restores group incoming calls still valid for this account, without interrupting answering or a call.
    func recoverGroupSnapshot(_ snapshot: CallSnapshot) {
        guard snapshot.state == .active || snapshot.state == .emptyGrace else {
            return
        }
        if let current = runtime, current.context.callID == snapshot.callID, isCurrent(current) {
            if current.media.isJoined {
                reconcileConnectedCall(snapshot)
                return
            }
            if current.context.localPhase != .incomingRinging {
                return
            }
        }
        let userIsInRoom = snapshot.members?.contains {
            $0.userPubkey == localPubkey && $0.status == .alreadyInRoom
        } == true
        if let invitation = snapshot.callInvitation, let deadline = invitation.deadlineAt,
           !CallDeadlineScheduler.hasExpired(deadline), !userIsInRoom {
            handleIncoming(snapshot)
        } else if let current = runtime, current.context.callID == snapshot.callID,
                  current.context.localPhase == .incomingRinging {
            // Only end incoming calls that are still waiting; one that has entered the answer flow has its result decided by the answer API.
            beginPassiveEnding(current: current)
        }
    }
}
