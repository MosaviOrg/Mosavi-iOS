//
//  CallSessionPresenting.swift
//  MOSS
//

import Foundation

/// Call page action callbacks; they carry the page instance so actions from an old page can be ignored.
@MainActor
protocol CallSessionPresentingDelegate: AnyObject {
    func callViewDidRequestAccept(_ view: any CallSessionPresenting)
    func callViewDidRequestEnd(_ view: any CallSessionPresenting)
    func callView(_ view: any CallSessionPresenting, setMicrophone enabled: Bool)
    func callView(_ view: any CallSessionPresenting, setCamera enabled: Bool)
    func callViewDidSwitchCamera(_ view: any CallSessionPresenting)
    func callViewDidSwitchAudio(_ view: any CallSessionPresenting)
    func callViewDidShowFullScreen(_ view: any CallSessionPresenting)
    func callView(_ view: any CallSessionPresenting, invite pubkeys: [String])
}

/// Provides a unified window handover capability for Presenters that need to reuse the call window across pages.
@MainActor
protocol CallWindowTransitionHosting: AnyObject {
    /// The window coordinator exclusive to the current Presenter.
    var windowCoordinator: CallWindowTransitionCoordinator { get }
    /// Captures the current screen and hands over the window; afterwards clear only cleans up this Presenter's page and media bindings.
    func takeWindowForTransition() -> CallWindowTransition?
    /// Receives the handed-over window; later presentation entries mount pages in the original window.
    func receiveWindow(_ transition: CallWindowTransition)
    /// After the page and media presentation finish layout, fades out the transition snapshot.
    func finishWindowTransition()
}

extension CallWindowTransitionHosting {
    /// Hands window capture and ownership release to the coordinator in one place.
    func takeWindowForTransition() -> CallWindowTransition? {
        windowCoordinator.takeWindowForTransition()
    }

    /// Hands the handed-over window and its transition snapshot to the coordinator to hold in one place.
    func receiveWindow(_ transition: CallWindowTransition) {
        windowCoordinator.receiveWindow(transition)
    }

    /// Ends the current window transition after the target page is ready.
    func finishWindowTransition() {
        windowCoordinator.finishWindowTransition()
    }
}

/// Page interface shared by DM and group calls; layout and user profiles are handled by the ViewManager.
@MainActor
protocol CallSessionPresenting: CallWindowTransitionHosting {
    var delegate: (any CallSessionPresentingDelegate)? { get set }
    func showIncoming(context: CallSessionContext, members: [CallActiveMember], showsPopup: Bool)
    /// Shows the create or join waiting page; callID may be empty while the caller is creating, and showing does not advance the session phase.
    func showJoining(context: CallSessionContext, members: [CallActiveMember])
    func beginAccepting()
    func showConnected()
    func showFullScreen()
    func updateMediaControls(_ settings: CallMediaSettings)
    func updateRoom(_ room: CallRoomMembers, context: CallSessionContext, localSource: StreamCallVideoSource?)
    func updateInviteAvailability()
    func stopDuration()
    func clear()
}
