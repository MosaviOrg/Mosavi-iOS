//
//  CallSessionController+Deadline.swift
//  MOSS
//

import Foundation

extension CallSessionController {
    /// While waiting for an answer, schedules the invitation expiry time; after answering, the timer is no longer started.
    func scheduleInvitationDeadline(_ current: CallSessionRuntime) {
        guard isCurrent(current), current.context.localPhase == .incomingRinging,
              let invitation = current.context.invitation,
              let deadline = invitation.deadlineAt, let callID = current.context.callID else {
            return
        }
        let key = CallDeadlineScheduler.Key(localSessionID: current.context.localSessionID, callID: callID, kind: .ring)
        deadlineScheduler.schedule(key, deadlineAt: deadline) { [weak self, weak current] in
            guard let self, let current, isCurrent(current),
                  current.context.localPhase == .incomingRinging else {
                return
            }
            ringtonePlayer.stop()
            endSystemCall(callID: callID, reason: .unanswered)
            reset()
        }
    }

    /// The optional join deadline returned by the API only constrains whether this device has joined.
    func scheduleJoinDeadline(credential: CallCredential, current: CallSessionRuntime) -> Bool {
        guard isCurrent(current), current.context.localPhase == .joining else {
            return false
        }
        guard let deadline = credential.joinDeadlineAt else {
            return true
        }
        let key = CallDeadlineScheduler.Key(
            localSessionID: current.context.localSessionID,
            callID: credential.callID,
            kind: .join
        )
        deadlineScheduler.schedule(key, deadlineAt: deadline) { [weak self, weak current] in
            guard let self, let current, isCurrent(current), current.context.localPhase == .joining,
                  !current.media.isJoined else {
                return
            }
            endCurrentCall(reason: .joinDeadlineExceeded)
        }
        return isCurrent(current) && current.context.localPhase == .joining
    }

    /// After the caller joins on this device, controls ringback by the server's absolute time; if missing, waits 45 seconds from the join moment.
    func scheduleOutgoingRingDeadline(_ current: CallSessionRuntime, deadlineAt: Int64?) {
        guard isCurrent(current), current.context.role == .caller,
              current.context.localPhase == .waitingRemote, current.media.isJoined,
              let callID = current.context.callID else {
            return
        }
        // When the create-call API lacks the field, derive a compatible deadline from the moment this device confirms joined.
        let deadline = deadlineAt ?? Int64(Date().addingTimeInterval(45).timeIntervalSince1970 * 1000)
        let key = CallDeadlineScheduler.Key(
            localSessionID: current.context.localSessionID,
            callID: callID,
            kind: .outgoingRing
        )
        deadlineScheduler.schedule(key, deadlineAt: deadline) { [weak self, weak current] in
            guard let self, let current, isCurrent(current), current.context.role == .caller,
                  current.context.localPhase == .waitingRemote, current.media.isJoined,
                  current.members.remotePubkeys(excluding: current.context.localPubkey).isEmpty else {
                return
            }
            // If this outgoing call is associated with CallKit, first fix it as unanswered; later unified cleanup does not overwrite the first end reason.
            endSystemCall(callID: callID, reason: .unanswered)
            switch current.context.chatType {
            case .dm:
                // A DM keeps the server MISSED failure page flow, immediately showing the timeout text and asynchronously submitting the end-call API.
                showOutgoingFailure(.timeout, current: current)
            case .group:
                // A group call only ends the local call, does not enter the failure page, and does not directly modify the group banner cache.
                endCurrentCall(reason: .outgoingRingingTimeout)
            default:
                return
            }
        }
    }

    /// Cancels the specified absolute deadline of the original session.
    func cancelDeadline(_ kind: CallDeadlineScheduler.Kind, context: CallSessionContext) {
        guard let callID = context.callID else {
            return
        }
        deadlineScheduler.cancel(.init(localSessionID: context.localSessionID, callID: callID, kind: kind))
    }
}
