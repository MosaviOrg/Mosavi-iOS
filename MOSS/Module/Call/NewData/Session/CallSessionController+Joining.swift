//
//  CallSessionController+Joining.swift
//  MOSS
//

import Foundation
import MossClientNet

/// Orchestrates the join flow shared by caller and callee: applies credentials, converges the terminal state, prepares system audio and joins Stream.
/// All async results are validated by Runtime ownership; specific media callbacks continue to be handled by the Media extension.
extension CallSessionController {
    /// Joins using the credentials returned by create or answer; the voice/video type is specified by the caller.
    func applyAndJoin(_ credential: CallCredential, current: CallSessionRuntime, mediaType: Bool) async {
        guard isCurrent(current), !Task.isCancelled else {
            return
        }
        // Apply the credentials based on the current context; an existing callID must match the response.
        var updated = current.context
        if let expected = updated.callID, expected != credential.callID {
            CallELog("CallSessionController ignored mismatched credential: \(credential.callID)")
            endCurrentCall(reason: .credentialMismatch)
            return
        }
        // Bind the server call info, keeping the user's media selection made during the wait.
        updated.callID = credential.callID
        updated.isVideo = mediaType
        updated.localPhase = .joining
        replaceContext(with: updated)
        // The ringback deadline in the caller credentials must be kept until the Stream joined callback; the callee does not use this deadline.
        current.outgoingRingDeadlineAt = credential.ringDeadlineAt
        stateStore.recordResponseVersion(
            callID: credential.callID,
            version: credential.stateVersion
        )
        // An end event may arrive before the request result, so first check whether the call has ended, to avoid continuing to join.
        applyStoredEndIfNeeded(credential: credential)
        guard isCurrent(current) else {
            return
        }
        // After confirming the call is still valid, update the waiting page.
        updateJoiningPresentation(credential: credential, current: current)
        // The join deadline also covers the system audio wait; when it has expired, stop the later join.
        guard scheduleJoinDeadline(credential: credential, current: current) else {
            return
        }
        // A session already bound to CallKit must first complete the system answer and wait for audio activation before it can be handed to Stream to join.
        guard await prepareSystemAudioIfNeeded(credential: credential, current: current) else {
            return
        }
        do {
            // Read the current configuration through a closure, so the media layer can still get the user's latest output selection after the async join.
            try await current.media.join(
                credential: credential,
                localUserID: current.context.localPubkey,
                settings: {
                    current.context.mediaSettingsForStream
                }
            )
        } catch {
            guard isCurrent(current), !Task.isCancelled else {
                return
            }
            CallELog("CallSessionController media join failed: \(error)")
            // A DM caller join failure enters the failure page immediately; the unified entry ends the old call by callID.
            if showOutgoingFailure(.generic, current: current) {
                return
            }
            // The callee and group calls keep using the original SDK error end flow.
            endCurrentCall(reason: .sdkError(error))
        }
    }

    /// Completes the system answer and waits for audio activation for a CallKit session; a normal in-App call does not need to wait.
    private func prepareSystemAudioIfNeeded(
        credential: CallCredential,
        current: CallSessionRuntime
    ) async -> Bool {
        // When not bound to CallKit, keep the existing flow and go directly to the Stream join phase.
        guard current.context.usesSystemCall else {
            return true
        }
        systemCallManager.completeAnswer(callID: credential.callID)
        let ready = await systemCallManager.waitForAudioActivation(callID: credential.callID)
        // The audio activation result may be late, and must not continue operating on an ended or replaced session.
        guard isCurrent(current), !Task.isCancelled else {
            return false
        }
        guard ready else {
            endCurrentCall(reason: .systemAudioActivationFailed)
            return false
        }
        return true
    }

    /// After credentials are applied, syncs members and join display; the caller reuses the original page, and the callee shows the waiting page after answering succeeds.
    private func updateJoiningPresentation(credential: CallCredential, current: CallSessionRuntime) {
        // Update the list in the create response by version first; an empty array means clear it.
        if current.context.role == .caller, let members = credential.members {
            current.members.apply(members, version: credential.stateVersion)
        }
        prepareMemberPresentation(current)
        if current.context.role == .callee {
            // The callee still shows the join page after answering succeeds; the response media type is applied by the presentation layer.
            current.presenter.showJoining(context: current.context, members: current.members.displayed)
        } else {
            // The caller reuses the existing page, keeping the popup state and selected members.
            current.presenter.updateMediaControls(current.context.mediaSettings)
        }
        refreshPresentation(current)
        publishGroupPresentationIfChanged()
    }
}
