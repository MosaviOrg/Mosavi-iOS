//
//  CallSessionController+OutgoingRetry.swift
//  MOSS
//

import Foundation

/// Manages the caller failure page and redial lifecycle: validates page actions, associates the redial Runtime, and restores redial state.
/// This extension does not interpret failure reasons and does not change the server end flow of the original call.
extension CallSessionController {
    /// Only clears the failure state, page and callbacks; calling it after the window is handed over does not cancel the new Runtime.
    func clearOutgoingFailurePresentation() {
        outgoingFailure = nil
        outgoingFailurePresenter.clear()
    }

    /// Closes or takes over the failure display, and cancels the redial preparation associated with that page.
    func dismissOutgoingFailure() {
        // Capture the associated instance before clearing the failure state; later cleanup must not read another new session instead.
        let retryRuntime = runtime.flatMap { current in
            current.context.localSessionID == outgoingFailure?.retrySessionID ? current : nil
        }
        clearOutgoingFailurePresentation()
        guard let retryRuntime else {
            return
        }
        // resetRuntime rechecks the instance and does not call back into failure display cleanup, keeping the calls one-directional.
        resetRuntime(retryRuntime)
    }

    /// The close action only accepts the failure page the current Controller is still showing.
    func closeOutgoingFailure(id: UUID) {
        guard let failure = outgoingFailure, failure.id == id else {
            return
        }
        dismissOutgoingFailure()
    }

    /// Redials with the original parameters; if the network check fails, the current failure page and usable buttons are kept.
    func retryOutgoingFailure(id: UUID) {
        guard let failure = outgoingFailure, failure.id == id,
              failure.retrySessionID == nil, runtime == nil else {
            return
        }
        startOutgoing(params: failure.params, retryFailureID: id)
    }

    /// Associates the redial before the state notification of creating the Runtime, so a synchronous close or takeover can find this session.
    func associateOutgoingRetry(id: UUID, context: CallSessionContext) -> Bool {
        guard let failure = outgoingFailure, failure.id == id,
              failure.retrySessionID == nil, runtime == nil else {
            return false
        }
        // The Context has fixed this session's identity; the caller creates the Runtime right after, with no async waiting in between.
        outgoingFailure?.retrySessionID = context.localSessionID
        outgoingFailurePresenter.setRetrying(true)
        return true
    }

    /// When permission or media preparation fails, cleans up this session, and restores the redial entry only if it still belongs to the original failure page.
    func finishOutgoingPreparationFailure(_ current: CallSessionRuntime) {
        guard isCurrent(current) else {
            return
        }
        // Save the display identity before cleanup; resetRuntime may close the page or start a new call while publishing state.
        let failure = outgoingFailure
        resetRuntime(current)
        guard let failure, failure.retrySessionID == current.context.localSessionID,
              runtime == nil, outgoingFailure?.id == failure.id,
              outgoingFailure?.retrySessionID == current.context.localSessionID else {
            return
        }
        // Only detach this redial association; the original parameters and prompt stay for the user to act again.
        outgoingFailure?.retrySessionID = nil
        outgoingFailurePresenter.setRetrying(false)
    }
}
