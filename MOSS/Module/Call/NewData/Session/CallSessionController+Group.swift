//
//  CallSessionController+Group.swift
//  MOSS
//

import MossClientUI
import Foundation
import MossClientDB

extension CallSessionController {
    /// When joining from a group banner, checks microphone and camera permissions first, and shows full screen after the answer request succeeds.
    func joinGroup(_ snapshot: CallSnapshot) {
        // A verified group join takes over the failure page and its not-yet-submitted redial preparation.
        dismissOutgoingFailure()
        if let current = runtime {
            guard current.context.callID == snapshot.callID else {
                MSAlert.callingNewBlock()
                return
            }
            if current.context.localPhase.allowsMediaControl {
                current.presenter.showFullScreen()
                return
            }
            // An existing incoming call answered from any entry uses the original session and does not request permissions again.
            if current.context.localPhase == .incomingRinging {
                acceptIncoming()
            }
            return
        }
        let context = CallSessionContext(
            localSessionID: UUID(),
            callID: snapshot.callID,
            conversationID: snapshot.conversationID,
            chatType: snapshot.chatType,
            localPubkey: localPubkey,
            role: .callee,
            peerPubkey: nil,
            invitation: nil,
            isVideo: snapshot.isVideo,
            localPhase: .preparing,
            mediaSettings: CallMediaSettings(cameraEnabled: snapshot.isVideo)
        )
        let current = beginSession(context)
        if let members = snapshot.members {
            current.members.apply(members, version: snapshot.stateVersion)
        }
        current.permissionTask = Task { [weak self, weak current] in
            guard let self, let current else {
                return
            }
            let granted = await current.media.requestCallPermission(requiresCamera: true)
            guard isCurrent(current), !Task.isCancelled else {
                return
            }
            current.permissionTask = nil
            guard granted else {
                reset()
                return
            }
            startAcceptRequest(current)
        }
    }

    /// Stops the local incoming call or ends the group call according to the group event.
    func handleGroupEnd(_ snapshot: CallSnapshot, current: CallSessionRuntime) {
        switch snapshot.state {
        case .active, .emptyGrace:
            guard current.context.invitation != nil,
                  current.context.localPhase == .incomingRinging || current.context.localPhase == .preparing else {
                return
            }
            beginPassiveEnding(current: current)
        case .ended, .failed:
            beginPassiveEnding(current: current)
        default: break
        }
    }
}
