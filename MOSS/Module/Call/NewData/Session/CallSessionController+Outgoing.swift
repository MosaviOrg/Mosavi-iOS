//
//  CallSessionController+Outgoing.swift
//  MOSS
//

import MossClientUI
import Foundation
import MossClientNet
import MossClientDB

/// Orchestrates the caller create flow: validates dial conditions, creates the Runtime, requests permissions and submits the create-call API.
/// After creation succeeds, hands the credentials to the common join flow; does not handle callee answering or Stream join details.
extension CallSessionController {
    /// Dials a DM call, reusing the common create flow.
    func startOutgoingDM(pubkey: String, isVideo: Bool) {
        // A DM uses the peer public key as the session identifier, and the create request does not carry a group invitation list.
        let params = makeCreateCallParams(
            conversationID: pubkey,
            chatType: .dm,
            isVideo: isVideo,
            invitees: nil
        )
        startOutgoing(params: params)
    }

    /// The group voice entry keeps the existing initial invitation parameters.
    func startOutgoingGroup(groupID: String, invitees: [String]) {
        // The initial invitees exclude this device's account and are deduplicated and sorted; an empty list can still create a group call.
        let members = Array(Set(invitees.filter { $0 != localPubkey })).sorted()
        let params = makeCreateCallParams(
            conversationID: groupID,
            chatType: .group,
            isVideo: false,
            invitees: members
        )
        startOutgoing(params: params)
    }

    /// Reads the original names shared by the call create and invite APIs, without using locally visible user aliases or group remarks.
    /// - Parameter groupID: The group ID of the group call; pass `nil` for 1v1.
    /// - Returns: The original names set in the current account and group metadata.
    func callRequestNames(groupID: String?) -> (username: String, groupName: String?) {
        // username is a required API field; when metadata has no name set, send an empty string and let the server handle it as a missing value.
        let username = AccountServiceInstance()?.userAccount?.metadata?.userName ?? ""
        var groupName: String?
        if let groupID {
            // Read the metadata name directly, to avoid sending a local group remark to other call participants.
            groupName = GroupMetadataOpr.shared.find(id: groupID)?.name
        }
        return (username, groupName)
    }

    /// Fills in the user name and optional group name required by the create-call API in one place, so the first dial and failure-page redial use the same request structure.
    /// - Parameters:
    ///   - conversationID: The peer pubkey for 1v1, the group ID for a group call.
    ///   - chatType: Conversation type of the current call.
    ///   - isVideo: Whether to create a video call.
    ///   - invitees: Initial invitation list of the group call; pass `nil` for 1v1.
    /// - Returns: Request parameters with name fields filled in, ready to submit to the create-call API.
    func makeCreateCallParams(
        conversationID: String,
        chatType: ChatType,
        isVideo: Bool,
        invitees: [String]?
    ) -> CreateCallParams {
        let groupID = chatType == .group ? conversationID : nil
        let names = callRequestNames(groupID: groupID)
        return CreateCallParams(
            conversationID: conversationID,
            chatType: chatType,
            username: names.username,
            groupName: names.groupName,
            isVideo: isVideo,
            invitees: invitees
        )
    }

    /// The first dial and failure-page redial share the original parameters; each action checks network and permissions, then submits the create-call API once.
    func startOutgoing(params: CreateCallParams, retryFailureID: UUID? = nil) {
        // A normal dial takes over the old failure page; a redial may only be initiated by the current failure display.
        if let retryFailureID {
            guard let failure = outgoingFailure, failure.id == retryFailureID,
                  failure.retrySessionID == nil else {
                return
            }
        } else {
            dismissOutgoingFailure()
        }
        // The current process maintains only one media session; prompt the user when a session already exists.
        guard runtime == nil else {
            MSAlert.callingNewBlock()
            return
        }
        // Check the network before the caller creates; when offline stay idle, to avoid starting permission requests and media preparation.
        guard NetworkTool.isReachability(showToast: false) else {
            // Use the call scenario's network state prompt, consistent with the text defined by the product.
            MSAlert.showCallToast(title: "call_no_network_precheck_tip".localized)
            return
        }
        // Keep the original values of the request parameters; a DM redial keeps the original peer and initial media type.
        let conversationID = params.conversationID
        let chatType = params.chatType
        let isVideo = params.isVideo
        // There is no callID before the create request returns, so use a separate localSessionID to isolate this outgoing call.
        let context = CallSessionContext(
            localSessionID: UUID(),
            callID: nil,
            conversationID: conversationID,
            chatType: chatType,
            localPubkey: localPubkey,
            role: .caller,
            peerPubkey: chatType == .dm ? conversationID : nil,
            invitation: nil,
            isVideo: isVideo,
            localPhase: .preparing,
            mediaSettings: CallMediaSettings(cameraEnabled: isVideo)
        )
        // Associate the redial before beginSession publishes state, so that a close or takeover in the notification can cancel this Runtime.
        if let retryFailureID, !associateOutgoingRetry(id: retryFailureID, context: context) {
            return
        }
        let current = beginSession(context)
        // A state notification may synchronously take over the call; an invalidated Runtime should not start the permission check.
        guard isCurrent(current) else {
            return
        }
        // Show the waiting list first without setting a version; whether the room is joined is updated by the Stream callback.
        seedOutgoingMembers(current, invitees: params.invitees)
        // The connection task is held by this Runtime and can be cancelled together when the session ends or is replaced.
        current.connectionTask = Task { [weak self, weak current] in
            guard let self, let current else {
                return
            }
            // Preparation and the request run serially in the same task, preserving the Runtime's cancellation and isolation of late results.
            guard await prepareOutgoing(current) else {
                return
            }
            await createOutgoingCall(current, params: params)
        }
    }

    /// Checks this outgoing call's permissions and starts the audio route observer; on permission failure restores the corresponding redial entry.
    private func prepareOutgoing(_ current: CallSessionRuntime) async -> Bool {
        // Group calls and video DMs check microphone and camera permissions; voice DMs check only the microphone.
        let granted = await current.media.requestCallPermission(requiresCamera: current.context.requiresCameraPermission)
        // A mutual dial or hang-up may occur while waiting for permissions; only the original session may continue handling the result.
        guard isCurrent(current), !Task.isCancelled else {
            return false
        }
        guard granted else {
            finishOutgoingPreparationFailure(current)
            return false
        }
        // Observe physical device changes only after permissions pass; the later reset removes the observer through media cleanup.
        current.media.startObservingAudioRoute()
        return true
    }

    /// After preparation completes, shows the waiting page and submits the create-call API once, handling success or failure by the original Runtime.
    private func createOutgoingCall(_ current: CallSessionRuntime, params: CreateCallParams) async {
        // After the async preparation returns, confirm again that the session is still valid, to avoid an old task closing a new failure page.
        guard isCurrent(current), !Task.isCancelled else {
            return
        }
        // Clean up old state after the waiting page receives the failure window; the old Presenter has released its window reference, so there is no window gap.
        if let transition = outgoingFailurePresenter.takeWindowForTransition() {
            current.presenter.receiveWindow(transition)
        }
        clearOutgoingFailurePresentation()
        transition(to: .creating)
        guard isCurrent(current), !Task.isCancelled else {
            return
        }
        // Decide the ringtone output before showing the waiting page, keeping later user selections.
        if !current.context.usesSystemCall {
            prepareRingtoneAudioOutput(current)
        }
        // Show a cancellable waiting page first, then request creating the call; the room is not joined yet.
        current.presenter.showJoining(context: current.context, members: current.members.displayed)
        refreshPresentation(current)
        publishGroupPresentationIfChanged()
        // Start the fade-out after the target page finishes layout; the API request continues in the current task without waiting for the animation to end.
        current.presenter.finishWindowTransition()
        do {
            // A single request creates the call; after the response returns, confirm again that this outgoing call is still valid.
            let credential = try await apiService.createCall(params: params)
            guard isCurrent(current), !Task.isCancelled else {
                // The create-call API has created the call on the server, but the original Runtime has been cancelled or replaced.
                // Use the callID from the late response to resend the end-call API best-effort, to avoid an unmanaged call keeping occupying a server call slot.
                CallILog("CallSessionController ending stale created call: localSessionID=\(current.context.localSessionID), callID=\(credential.callID)")
                notifyServerCallEnded(callID: credential.callID)
                return
            }
            if params.chatType == .group {
                // The create response only provides failure member feedback this time, and does not take part in versioned member list convergence.
                CallToastPresenter.showGroupInviteFeedback(
                    incompatibleMembers: credential.incompatibleMembers,
                    busyMembers: credential.busyMembers,
                    invitedMemberCount: params.invitees?.count ?? 0,
                    groupID: params.conversationID
                )
            }
            // Play the ringback tone immediately after creation succeeds.
            if current.context.role == .caller, !current.context.usesSystemCall {
                ringtonePlayer.start(scenario: .outgoing, audioDevice: current.context.mediaSettings.audioDevice)
            }
            // The create-call API follows the request media type, and hands over to the common join flow.
            await applyAndJoin(credential, current: current, mediaType: params.isVideo)
        } catch {
            guard isCurrent(current), !Task.isCancelled else {
                return
            }
            CallELog("CallSessionController create failed: \(error)")
            // The create-call API failure goes to the unified entry first; the DM failure page and the version-incompatible dialog return as taken over.
            if showOutgoingFailure(.api(error), current: current) {
                return
            }
            // Group create errors not matched keep the original handling: clean up the session and waiting page, then show the generic API error.
            reset()
            error.showApiErrorToast()
        }
    }

    /// Initializes the waiting list with the context at creation, for page display before server credentials are obtained.
    private func seedOutgoingMembers(_ current: CallSessionRuntime, invitees: [String]?) {
        // Show the peer as waiting first; update after the Stream join callback is received.
        if let peer = current.context.peerPubkey {
            current.members.seed([CallActiveMember(userPubkey: peer, status: .alreadyRinging)])
        } else if current.context.chatType == .group {
            // This device is first; invited members keep the order already deduplicated and sorted by the create parameters.
            // After creation succeeds, replace the waiting list with the full list in the response.
            let waitingPubkeys = [current.context.localPubkey] + (invitees ?? [])
            current.members.seed(waitingPubkeys.map { CallActiveMember(userPubkey: $0, status: .joining) })
        }
    }

}
