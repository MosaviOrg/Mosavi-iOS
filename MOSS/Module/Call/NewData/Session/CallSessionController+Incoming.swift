//
//  CallSessionController+Incoming.swift
//  MOSS
//

import Foundation
import MossClientNet
import MossClientDB

extension CallSessionController {
    /// Validates and applies a realtime incoming call snapshot by version; an invalid snapshot does not enter the state store or the Session.
    func applyIncomingSnapshot(_ snapshot: CallSnapshot, usesSystemCall: Bool = false) {
        guard isValidIncoming(snapshot) else {
            return
        }
        // The group presentation version is independent of the call state version; update the banner first, then judge whether the business snapshot is a duplicate.
        if snapshot.chatType == .group {
            updateGroupPresentation(snapshot)
        }
        switch applySnapshot(snapshot) {
        case .applied:
            CallILog("CallSessionController applied incoming: \(snapshot.callID), version: \(snapshot.stateVersion)")
            handleIncoming(snapshot, usesSystemCall: usesSystemCall)
        case .ignoredOldVersion:
            CallDLog("CallSessionController ignored old incoming: \(snapshot.callID), version: \(snapshot.stateVersion)")
        case .ignoredDuplicate:
            CallDLog("CallSessionController ignored duplicate incoming: \(snapshot.callID), version: \(snapshot.stateVersion)")
        }
    }

    /// Creates an incoming call when a new invitation is received; updates the deadline when the same call is still ringing.
    func handleIncoming(_ snapshot: CallSnapshot, usesSystemCall: Bool = false) {
        // Map the snapshot to a unified invitation; stop handling if there is no valid invitation.
        guard let invitation = snapshot.callInvitation else {
            return
        }
        // A valid new incoming call can take over the failure page, including when the user is checking redial permissions; an expired invitation must not interrupt a redial.
        if outgoingFailure != nil,
           invitation.deadlineAt.map({ !CallDeadlineScheduler.hasExpired($0) }) ?? true {
            dismissOutgoingFailure()
        }
        // Handle updates to an existing session and mutual-dial replacement first, then decide whether to create a new incoming call.
        guard prepareForIncomingSession(snapshot, invitation: invitation) else {
            return
        }
        // Check the absolute deadline before showing a new incoming call, to avoid an expired invitation ringing again.
        if let deadline = invitation.deadlineAt, CallDeadlineScheduler.hasExpired(deadline) {
            return
        }
        // Each new incoming call uses its own local session identifier, and saves the invitation and initial media configuration.
        let context = CallSessionContext(
            localSessionID: UUID(),
            callID: snapshot.callID,
            conversationID: snapshot.conversationID,
            chatType: snapshot.chatType,
            localPubkey: localPubkey,
            role: .callee,
            peerPubkey: snapshot.chatType == .dm ? snapshot.callerPubkey : nil,
            invitation: invitation,
            isVideo: snapshot.isVideo,
            localPhase: .incomingRinging,
            mediaSettings: CallMediaSettings(cameraEnabled: snapshot.isVideo),
            usesSystemCall: usesSystemCall
        )
        let current = beginSession(context)
        // The first display uses the member list and its presentation version provided by the snapshot.
        if let members = snapshot.members {
            current.members.apply(members, version: snapshot.stateVersion)
        }
        // A normal incoming call activates the ringtone audio first, then shows the page according to the actual system output.
        if !usesSystemCall {
            prepareRingtoneAudioOutput(current)
            ringtonePlayer.start(scenario: .incoming, audioDevice: current.context.mediaSettings.audioDevice)
            if let audioDevice = current.media.currentAudioDevice {
                current.context.mediaSettings.audioDevice = audioDevice
            }
        }
        // A system call is shown and rung by CallKit, while a normal incoming call uses the App popup, ringtone and vibration.
        current.presenter.showIncoming(
            context: current.context,
            members: current.members.displayed,
            showsPopup: !usesSystemCall
        )
        // Schedule the invitation deadline while not yet answered, and confirm the session is still valid after scheduling.
        scheduleInvitationDeadline(current)
        guard isCurrent(current) else {
            return
        }
        // Check permissions asynchronously after receiving the incoming call; end the call if permission is denied.
        requestIncomingPermission(current, context: context)
    }

    /// Checks the permissions required by the incoming call, ignoring late results of an ended or replaced session.
    private func requestIncomingPermission(_ current: CallSessionRuntime, context: CallSessionContext) {
        current.permissionTask = Task { [weak self, weak current] in
            guard let self, let current else {
                return
            }
            // Group incoming calls and video DMs check camera and microphone; voice DMs check only the microphone.
            let granted = await current.media.requestCallPermission(requiresCamera: context.requiresCameraPermission)
            // The permission result may be late; confirm the original session is still valid before running the decline handling.
            guard isCurrent(current), !Task.isCancelled else {
                return
            }
            current.permissionTask = nil
            if !granted {
                endCurrentCall(reason: .permissionDenied)
            }
        }
    }

    /// Updates an existing incoming call or replaces a mutual-dial outgoing call; returns whether to continue creating a new incoming session.
    private func prepareForIncomingSession(_ snapshot: CallSnapshot, invitation: CallInvitation) -> Bool {
        // When idle, leave it to the caller to continue checking the deadline and creating the incoming call.
        guard let current = runtime else {
            return true
        }
        // For the same call, the invitation deadline is only updated while waiting for an answer.
        if current.context.callID == snapshot.callID {
            if current.context.localPhase == .incomingRinging {
                current.context.invitation?.deadlineAt = invitation.deadlineAt
                scheduleInvitationDeadline(current)
            }
            return false
        }
        // When both sides dial at the same time, allow the other party's incoming call to replace this device's outgoing call that is still being created.
        let canReplace = current.context.peerPubkey != nil && current.context.peerPubkey == snapshot.callerPubkey &&
            current.context.role == .caller &&
            (current.context.localPhase == .preparing || current.context.localPhase == .creating)
        guard canReplace else {
            return false
        }
        // An expired mutual-dial invitation must not replace the existing outgoing call; a valid invitation cleans up the old session first and then creates a new one.
        if let deadline = invitation.deadlineAt, CallDeadlineScheduler.hasExpired(deadline) {
            return false
        }
        reset()
        return true
    }

    /// After tapping answer, cancels the invitation deadline; the ringtone is handed over after Stream join.
    func acceptIncoming() {
        // Only the incoming-ringing phase accepts the action; later phases intercept repeated answers.
        guard let current = runtime, current.context.localPhase == .incomingRinging,
              current.context.callID != nil else {
            return
        }
        // After answering, cancel the invitation deadline; the ringtone keeps playing until Stream join, to avoid closing the audio session early and changing the output device.
        cancelDeadline(.ring, context: current.context)
        // Switch phase and show the answering state first, then start async resource preparation and the request.
        transition(to: .preparing)
        current.presenter.beginAccepting()
        startAcceptRequest(current)
    }

    /// Incoming call answer and active join share this request, sent only once each time.
    func startAcceptRequest(_ current: CallSessionRuntime) {
        guard let callID = current.context.callID else {
            return
        }
        // Save the answer task, cancelled when the call ends.
        current.connectionTask = Task { [weak self, weak current] in
            guard let self, let current else {
                return
            }
            // The Task may already have been hung up or replaced by a new session before scheduling; an invalidated instance must not start observing or send the answer API.
            guard isCurrent(current), !Task.isCancelled else {
                return
            }
            // The incoming call and group banner entries have handled permissions; start observing physical device changes before submitting the answer request.
            current.media.startObservingAudioRoute()
            do {
                // Submit the answer API once; after the response returns, confirm the original Runtime and task are still valid.
                let credential = try await apiService.acceptCall(callID: callID)
                guard isCurrent(current), !Task.isCancelled else {
                    return
                }
                // A successful answer follows the response media type, reusing the common credential application and join flow.
                await applyAndJoin(credential, current: current, mediaType: credential.isVideo)
            } catch {
                guard isCurrent(current), !Task.isCancelled else {
                    return
                }
                CallELog("CallSessionController accept failed: \(error)")
                // On answer failure, prompt the API error, and uniformly run the server end and local cleanup.
                endCurrentCall(reason: .acceptRequestFailed(error))
            }
        }
    }

    /// WS and Push share the current account, conversation type and invitation validation.
    func isValidIncoming(_ snapshot: CallSnapshot) -> Bool {
        switch snapshot.chatType {
        case .dm:
            return isValidDMIncoming(snapshot)
        case .group:
            return isValidGroupIncoming(snapshot)
        default:
            CallDLog("CallSessionController ignored unsupported incoming type: \(snapshot.callID)")
            return false
        }
    }

    /// Validates the ringing state of a DM incoming call and the callee identity of the current account.
    private func isValidDMIncoming(_ snapshot: CallSnapshot) -> Bool {
        // Only show an incoming call for the ringing state.
        guard snapshot.state == .ringing else {
            CallDLog("CallSessionController ignored incoming with state: \(snapshot.state.rawValue)")
            return false
        }
        // Only handle incoming calls received by the current account.
        guard let calleePubkey = snapshot.calleePubkey, calleePubkey == localPubkey else {
            CallELog("CallSessionController ignored incoming for another callee: \(snapshot.callID)")
            return false
        }
        return true
    }

    /// Validates the account, group identity, invitation fields, group membership and this ringing invitation state of a group incoming call.
    private func isValidGroupIncoming(_ snapshot: CallSnapshot) -> Bool {
        // First confirm the group call is still valid, the invitation fields are complete, and the current account still belongs to the group.
        guard snapshot.state == .active || snapshot.state == .emptyGrace,
              let inviter = snapshot.inviterPubkey, inviter.isEmpty == false,
              snapshot.inviteDeadlineAt != nil,
              GroupMemberOpr.shared.find(groupId: snapshot.conversationID, pubkey: localPubkey) != nil else {
            CallELog("CallSessionController ignored invalid group invitation: \(snapshot.callID)")
            return false
        }
        // Group membership only proves the account belongs to the group, not that the current account is the target of this invitation.
        // The server marks invited accounts still ringing as alreadyRinging, to avoid an old account token making other accounts in the same group ring by mistake.
        return snapshot.members?.contains {
            $0.userPubkey == localPubkey && $0.status == .alreadyRinging
        } ?? false
    }
}
