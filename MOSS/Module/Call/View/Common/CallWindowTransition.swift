//
//  CallWindowTransition.swift
//  MOSS
//

import SnapKit
import UIKit

/// Handed over with the Presenter on the same window, using a static snapshot to cover the picture during page replacement and media cleanup.
@MainActor
final class CallWindowTransition {
    /// The window held by the current receiver; does not hold the Runtime, media or the old Presenter.
    let window: CallingFloatWindow
    /// Picture used only for the transition, released on completion, cancellation or the next switch.
    private var snapshotView: UIView?
    /// Updated on every capture or cancel, so an old animation's completion callback cannot operate on a new snapshot.
    private var transitionID = UUID()

    /// Wraps an existing window; the first creation does not change visibility or page ownership.
    init(window: CallingFloatWindow) {
        self.window = window
    }

    /// Captures the currently visible picture before the original page or tracks are cleaned up; consecutive switches include the previous frame that is fading out.
    func capture() {
        // Read the screen's current picture first, then cancel the old animation, to avoid jumping back to the old animation's start on a quick failure.
        let nextSnapshot = UIAccessibility.isReduceMotionEnabled ? nil : window.snapshotView(afterScreenUpdates: false)
        cancel()
        guard let nextSnapshot else { return }
        nextSnapshot.isUserInteractionEnabled = false
        nextSnapshot.accessibilityElementsHidden = true
        window.addSubview(nextSnapshot)
        nextSnapshot.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        snapshotView = nextSnapshot
        window.layoutIfNeeded()
    }

    /// Called after the target page is mounted and currentView is updated; the animation runs independently and does not block the API request.
    func finish() {
        window.layoutIfNeeded()
        guard let snapshotView else { return }
        guard !UIAccessibility.isReduceMotionEnabled else {
            cancel()
            return
        }
        // Replacing rootViewController may remove the window's original subviews; add the snapshot back within the same main-thread turn before starting the animation.
        if snapshotView.superview !== window {
            window.addSubview(snapshotView)
            snapshotView.snp.remakeConstraints { make in
                make.edges.equalToSuperview()
            }
            window.layoutIfNeeded()
        }
        // After the root page is mounted, always let the old picture cover the target page, while the target page can still handle touches directly.
        window.bringSubviewToFront(snapshotView)
        let id = transitionID
        UIView.animate(withDuration: 0.2, delay: 0, options: [.curveEaseInOut, .allowUserInteraction]) {
            snapshotView.alpha = 0
        } completion: { [weak self, weak snapshotView] _ in
            guard let self, transitionID == id else { return }
            snapshotView?.removeFromSuperview()
            self.snapshotView = nil
        }
    }

    /// Cancel only releases this snapshot; the window is handled by the current Presenter on its end or handover path.
    func cancel() {
        // Invalidate the completion callback first, then remove the animation, so the cancel callback does not affect later transitions.
        transitionID = UUID()
        snapshotView?.layer.removeAllAnimations()
        snapshotView?.removeFromSuperview()
        snapshotView = nil
    }
}
