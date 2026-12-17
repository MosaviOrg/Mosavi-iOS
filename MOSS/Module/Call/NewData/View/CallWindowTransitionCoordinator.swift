//
//  CallWindowTransitionCoordinator.swift
//  MOSS
//

import UIKit

/// Manages call Presenter window ownership and cross-page transitions in one place, so an old Presenter does not clean up a window that was handed over.
@MainActor
final class CallWindowTransitionCoordinator {
    /// The call window currently held by the owning Presenter; set to nil immediately after the window is handed over.
    private(set) var window: CallingFloatWindow?
    /// The transition snapshot carried by the current window; must be held until completion or reset so the animation can clean up the snapshot correctly.
    private var windowTransition: CallWindowTransition?

    /// Returns the current window; creates a new instance when the Presenter has not yet obtained a window.
    func ensureWindow() -> CallingFloatWindow {
        if let window {
            return window
        }
        let window = CallingFloatWindow()
        self.window = window
        return window
    }

    /// Captures the current screen and gives up window ownership, so later cleanup by the old Presenter does not hide this window.
    func takeWindowForTransition() -> CallWindowTransition? {
        guard let window else {
            return nil
        }
        // On consecutive handovers, reuse the existing transition object; capture cancels the previous animation and replaces the snapshot.
        let transition = windowTransition ?? CallWindowTransition(window: window)
        transition.capture()
        self.window = nil
        windowTransition = nil
        return transition
    }

    /// Receives the window and snapshot handed over by another Presenter; later pages keep mounting on the same window.
    func receiveWindow(_ transition: CallWindowTransition) {
        window = transition.window
        windowTransition = transition
    }

    /// Reveals the new page after the target page finishes layout; the transition object is kept to handle consecutive window handovers.
    func finishWindowTransition() {
        windowTransition?.finish()
    }

    /// Releases the snapshot and window still held; does not affect the new holder if the window has been handed over.
    func reset() {
        windowTransition?.cancel()
        windowTransition = nil
        window?.currentView = nil
        window?.rootViewController = nil
        window?.isHidden = true
        window = nil
    }
}
