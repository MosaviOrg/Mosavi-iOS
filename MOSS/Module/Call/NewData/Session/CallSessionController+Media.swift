//
//  CallSessionController+Media.swift
//  MOSS
//

import MossClientUI
import Foundation
import MossClientNet

extension CallSessionController: StreamCallMediaControllerDelegate {
    /// After this device joins, switches to the waiting phase, the caller registers the ringback deadline, and reports to the server once.
    func streamCallMediaControllerDidJoin(_ controller: StreamCallMediaController) {
        guard let current = runtime, current.media === controller,
              current.context.localPhase == .joining, let callID = current.context.callID else {
            return
        }
        var updated = current.context
        updated.localPhase = .waitingRemote
        replaceContext(with: updated)
        cancelDeadline(.join, context: updated)
        // The joining phase is bounded by the join deadline; after joining is confirmed, the ring deadline takes over the remote-waiting phase.
        let outgoingRingDeadlineAt = current.outgoingRingDeadlineAt
        scheduleOutgoingRingDeadline(current, deadlineAt: outgoingRingDeadlineAt)
        // The callee keeps ringing while answering; after joining, the current audio session is handed to Stream directly.
        if updated.role == .callee {
            ringtonePlayer.stopForMediaSessionHandoff()
        }
        current.members.markJoined(updated.localPubkey)
        if updated.chatType == .group {
            // Stream has confirmed this device joined, so delete the earlier local not-joined record by call instance.
            CallLocalRecordStore.removeNotJoined(callID: callID, groupID: updated.conversationID)
        }
        // A normal App caller keeps the microphone off while waiting, and only syncs the camera settings.
        // The callee and a CallKit caller continue to sync the full input settings.
        if updated.role == .caller && !updated.usesSystemCall {
            syncCameraSettings(current)
        } else {
            syncInputSettings(current)
        }
        syncSystemCallMuted(current)
        refreshPresentation(current)
        if isCurrent(current) {
            publishGroupPresentationIfChanged()
        }
        evaluateConnection(current)
        reportJoined(current)
    }

    /// Records a Stream in-room member; its pubkey is not required to match the call target.
    func streamCallMediaController(
        _ controller: StreamCallMediaController,
        participantDidJoin participant: StreamCallParticipant
    ) {
        guard let current = mediaRuntime(controller) else {
            return
        }
        current.members.join(participant)
        refreshPresentation(current)
        publishGroupPresentationIfChanged()
        evaluateConnection(current)
    }

    /// A media update does not restore an instance that has left, nor re-add a display member removed by a snapshot.
    func streamCallMediaController(
        _ controller: StreamCallMediaController,
        participantDidUpdate participant: StreamCallParticipant
    ) {
        guard let current = mediaRuntime(controller), current.members.update(participant) else {
            return
        }
        refreshPresentation(current)
        publishGroupPresentationIfChanged()
    }

    /// Updates the list after a member leaves; a DM with no other members ends actively, while a group call waits for the server end notification.
    func streamCallMediaController(
        _ controller: StreamCallMediaController,
        participantDidLeave participant: StreamCallParticipant
    ) {
        guard let current = mediaRuntime(controller),
              current.members.remove(
                  participant,
                  localPubkey: current.context.localPubkey,
                  localJoined: current.media.isJoined
              ) else {
            return
        }
        refreshPresentation(current)
        publishGroupPresentationIfChanged()
        // The group call lifecycle is maintained by the server; a member leaving only updates the page and does not end the call based on local headcount.
        guard current.context.chatType == .dm else {
            return
        }
        // DM: end immediately when the peer has left the room and there are no pending-join members.
        guard current.members.hasNoOtherMembers(localPubkey: current.context.localPubkey) else {
            return
        }
        CallILog("CallSessionController departure empty: \(current.context.callID ?? "none")")
        endCurrentCall(reason: .remoteMembersLeft)
    }

    /// Saves this device's Stream video source and refreshes the current page.
    func streamCallMediaController(
        _ controller: StreamCallMediaController,
        localVideoSourceDidUpdate source: StreamCallVideoSource?
    ) {
        guard let current = runtime, current.media === controller, isCurrent(current) else {
            return
        }
        current.localVideoSource = source
        refreshPresentation(current)
    }

    /// After media leaves and the client disconnects, continues the active or passive end flow according to the current end phase.
    func streamCallMediaControllerDidLeaveCall(_ controller: StreamCallMediaController) {
        guard let current = runtime, current.media === controller else {
            return
        }
        // After an active end enters ending, only wait for media wrap-up; the end-call API is an independent notification and does not take part in the Runtime lifecycle.
        if current.context.localPhase == .ending {
            finishEnding(current)
            return
        }
        guard isCurrent(current),
              current.context.localPhase == .joining || current.context.localPhase.allowsMediaControl else {
            return
        }
        beginPassiveEnding(current: current)
    }

    /// After a system route change, saves the actual output and refreshes the page.
    func streamCallMediaController(
        _ controller: StreamCallMediaController,
        audioDeviceDidChange device: CallAudioDevice
    ) {
        guard let current = runtime, current.media === controller, isCurrent(current) else {
            return
        }
        current.context.mediaSettings.audioDevice = device
        presentMediaSettings(current)
    }
}

extension CallSessionController {
    /// Reports that this device has joined the room; updates the version only if the call is still valid when the response returns.
    private func reportJoined(_ current: CallSessionRuntime) {
        guard let callID = current.context.callID else {
            return
        }
        current.reportTask = Task { [weak self, weak current] in
            guard let self, let current, isCurrent(current), !Task.isCancelled else {
                return
            }
            do {
                let hint = try await apiService.reportJoined(callID: callID)
                guard isCurrent(current), !Task.isCancelled else {
                    return
                }
                stateStore.recordResponseVersion(callID: callID, version: hint.stateVersion)
            } catch {
                guard isCurrent(current), !Task.isCancelled else {
                    return
                }
                CallELog("CallSessionController report joined failed, callID: \(callID), error: \(error)")
            }
        }
    }

    /// Maps the current in-room media instance to a Runtime that can handle member events.
    /// The Stream member subscription may keep calling back before the end request completes, so the media instance, actual join state and local phase must all be checked.
    private func mediaRuntime(_ controller: StreamCallMediaController) -> CallSessionRuntime? {
        guard let current = runtime,
              // Each Runtime owns one media controller, to avoid late events of an old media instance modifying the current call.
              current.media === controller,
              // The local phase and the Stream join state are maintained separately; member events should only act on an instance actually still in the room.
              current.media.isJoined,
              // During ending, media has not finished leaving and the subscription may still call back; member state must not keep being updated now.
              current.context.localPhase.allowsMediaControl else {
            return nil
        }
        return current
    }

    /// Connects once this device and at least one other user have joined, starting the timer only once.
    private func evaluateConnection(_ current: CallSessionRuntime) {
        guard isCurrent(current), current.media.isJoined, current.context.localPhase == .waitingRemote,
              !current.members.remotePubkeys(excluding: current.context.localPubkey).isEmpty else {
            return
        }
        transition(to: .connected)
        // After the other party joins, stop the caller ringback, then sync the final media settings.
        if current.context.role == .caller {
            cancelDeadline(.outgoingRing, context: current.context)
            ringtonePlayer.stopForMediaSessionHandoff()
        }
        syncInputSettings(current)
        current.presenter.showConnected()
        // waitingRemote turns into connected only once, so each Runtime prompts at most once.
        MSAlert.callToastConnected()
        // Start monitoring network quality after connecting; no poor network prompt during the waiting phase.
        current.media.startNetworkQualityMonitoring()
    }

    /// Refreshes the members, video and invite button of the current call page.
    func refreshPresentation(_ current: CallSessionRuntime) {
        guard isCurrent(current) else {
            return
        }
        current.presenter.updateRoom(current.members, context: current.context, localSource: current.localVideoSource)
        current.presenter.updateInviteAvailability()
    }
}
