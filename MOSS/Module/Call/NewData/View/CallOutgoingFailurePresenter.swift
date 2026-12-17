//
//  CallOutgoingFailurePresenter.swift
//  MOSS
//

import Foundation
import MossClientDB
import SnapKit
import UIKit

/// The DM failure page is independent of the media Presenter, so it can still be shown and receive user actions after the original Runtime is cleaned up.
@MainActor
final class CallOutgoingFailurePresenter: CallWindowTransitionHosting {
    /// Attaches the display identity to button actions and forwards them to the single flow orchestrator.
    var onClose: ((UUID) -> Void)?
    var onRetry: ((UUID) -> Void)?
    /// Holds the current failure window and the transition snapshot received from the waiting page.
    let windowCoordinator = CallWindowTransitionCoordinator()
    /// The failure page mounted directly on the window; this Presenter is still responsible for removing it after the window is handed over.
    private var failureView: CallOutgoingFailureView?
    /// Prepares the page and profile first, then the Session hands over the old window and cleans up media, avoiding initializing the page after cleanup.
    func prepare(_ failure: CallOutgoingFailure) {
        clear()
        // Create a standalone View first; mount it after the window handover and the original Runtime cleanup complete.
        let view = CallOutgoingFailureView()
        // The failure page only shows the DM peer, reusing the waiting page's profile and alias entry.
        let metadata = UserMetadataOpr.shared.find(pubkey: failure.params.conversationID)
        view.configure(
            name: metadata?.callName,
            avatarURL: metadata?.callAvatartURL,
            backgroundURL: AccountServiceInstance()?.userAccount?.metadata?.pictureURL,
            message: failure.message
        )
        // Only capture the display UUID; the page does not extend the lifetime of the Session Controller or the old Runtime.
        let id = failure.id
        view.onClose = { [weak self] in self?.onClose?(id) }
        view.onRetry = { [weak self] in self?.onRetry?(id) }
        failureView = view
    }

    /// Shows the failure page in the received original window; creates a window only when there is none to hand over.
    func show() {
        guard let failureView else {
            return
        }
        // When reusing the original window, detach the old root controller first and then mount the failure page directly, to avoid leftover old page hierarchy.
        let window = windowCoordinator.ensureWindow()
        window.rootViewController = nil
        window.addSubview(failureView)
        failureView.snp.remakeConstraints { make in
            make.edges.equalToSuperview()
        }
        window.currentView = failureView
        // Even without a transition snapshot, finish layout first to ensure the touch area and safe area constraints are updated.
        window.layoutIfNeeded()
        finishWindowTransition()
    }

    /// Locks the right button during the redial check and keeps the left close entry.
    func setRetrying(_ isRetrying: Bool) {
        failureView?.setRetrying(isRetrying)
    }

    /// Clears view callbacks and the window; old button events are still protected by the Session's UUID check.
    func clear() {
        clearFailureView()
        // A handed-over window reference is nil, so the following only cleans up a window still held by this Presenter.
        windowCoordinator.reset()
    }

    /// Clears the failure page's button callbacks, view hierarchy and held references, regardless of whether the window has been handed over.
    private func clearFailureView() {
        // The failure page is a direct subview of the window; remove it explicitly even if the window has been handed over, to avoid covering the new waiting page.
        failureView?.onClose = nil
        failureView?.onRetry = nil
        failureView?.removeFromSuperview()
        failureView = nil
    }
}
