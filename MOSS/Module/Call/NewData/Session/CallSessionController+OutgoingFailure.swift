//
//  CallSessionController+OutgoingFailure.swift
//  MOSS
//

import MossClientUI
import Foundation
import MossClientNet

/// Handles caller failures before connecting: identifies the error type, builds the failure display and releases the original call Runtime.
/// Failure page closing and redial state are managed by the OutgoingRetry extension, to avoid recoupling display state with call resources.
extension CallSessionController {
    /// Takes over caller failures before connecting in one place; losing a mutual dial is cleaned up silently, version incompatibility keeps the waiting page, and other DM failures enter the Recall page.
    @discardableResult
    func showOutgoingFailure(
        _ reason: CallOutgoingFailureReason,
        current: CallSessionRuntime
    ) -> Bool {
        // The failure entry only handles a caller not yet connected, to avoid changing the callee and normal call end flows.
        guard isCurrent(current), current.context.role == .caller,
              current.context.localPhase != .connected else {
            return false
        }
        // 8613 means the call initiated by the peer has won, so this DM outgoing call is not a real call failure.
        if current.context.chatType == .dm,
           case .api(let error) = reason,
           error.mossApiCode == .callGlareLost {
            // Only release the waiting page and resources of the losing outgoing call; the incoming call arriving afterwards sets up the callee session through the existing entry.
            resetRuntime(current)
            return true
        }
        // A version-incompatible error uses the confirmation dialog on the waiting page, without releasing the Runtime or creating Recall failure data.
        if showVersionIncompatibleAlertIfNeeded(reason, current: current) {
            return true
        }
        // Except for version incompatibility, only DM failures enter the Recall page; group chats and other types are returned to the caller to handle.
        guard current.context.chatType == .dm else {
            return false
        }
        let context = current.context
        // The DM Recall does not depend on the original call stack, and rebuilds the peer, media type and create-call name parameters from the session context.
        let params = makeCreateCallParams(
            conversationID: context.conversationID,
            chatType: context.chatType,
            isVideo: context.isVideo,
            invitees: nil
        )
        let failure = CallOutgoingFailure(
            params: params,
            message: reason.message
        )
        // Prepare the target page first, then keep the current picture and hand over the window before the tracks are unbound.
        outgoingFailurePresenter.prepare(failure)
        outgoingFailure = failure
        if let transition = current.presenter.takeWindowForTransition() {
            outgoingFailurePresenter.receiveWindow(transition)
        }
        // Having a callID means the server has already created the call; use the old account service to notify the server of the end independently.
        if let callID = context.callID {
            notifyServerCallEnded(callID: callID)
        }
        // The original Presenter has released its window reference; only release the original Runtime, and the independent failure display and transition snapshot continue to be kept.
        resetRuntime(current)
        // A state notification may synchronously take over the call; the old failure page must not override a new session established during the notification.
        guard runtime == nil, outgoingFailure?.id == failure.id else {
            return true
        }
        outgoingFailurePresenter.show()
        return true
    }

    /// Identifies the version-incompatible error of the create-call API, and shows the confirmation dialog for DM or group scenarios.
    /// - Parameters:
    ///   - reason: The business reason that entered the unified failure entry; only API error codes 8615 and 8616 are handled.
    ///   - current: The Runtime where the failure occurred, used to confirm session ownership of the button callback.
    /// - Returns: Whether this failure has been taken over by the version-incompatible flow.
    private func showVersionIncompatibleAlertIfNeeded(
        _ reason: CallOutgoingFailureReason,
        current: CallSessionRuntime
    ) -> Bool {
        guard reason.isVersionIncompatible else {
            return false
        }

        // DM and group share the post-confirmation wrap-up logic, and may only end the original Runtime that the dialog belongs to.
        let endCallHandler = { [weak self, weak current] in
            guard let self, let current, self.isCurrent(current) else {
                return
            }
            // Use the unified active end entry to record the end reason; without a callID, the end-call API is not submitted.
            self.endCurrentCall(reason: .userRequested)
        }
        switch current.context.chatType {
        case .dm:
            // On version incompatibility, write a gray plaintext notification in the current language, visible only to the current account, to the DM.
            CallLocalRecordStore.recordDMVersionIncompatible(
                peerPubkey: current.context.conversationID,
                callerPubkey: current.context.localPubkey,
                isVideo: current.context.isVideo
            )
            // A DM waits for the user to understand why the peer is incompatible, then cleans up the waiting page and media resources.
            MSAlert.showCallVersionIncompatibleAlert(handler: endCallHandler)
        case .group:
            // When the create-call API fails, write a gray plaintext notification visible only to the current account to the group chat.
            CallLocalRecordStore.recordAllVersionIncompatible(
                groupID: current.context.conversationID,
                callerPubkey: current.context.localPubkey
            )
            // Group creation has no usable credentials; wait for user confirmation and then release the local session resources in one place.
            MSAlert.showGroupAllVersionIncompatibleAlert(handler: endCallHandler)
        default:
            return false
        }
        return true
    }
}
