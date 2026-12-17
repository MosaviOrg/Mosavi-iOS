//
//  CallGroupViewManager.swift
//  MOSS
//

import MossClientDB
import MossKit
import UIKit

/// Manages the group call page and timer, handing user actions to the Session.
@MainActor
final class CallGroupViewManager: CallSessionPresenting {
    /// Receiver of business actions of the group call.
    weak var delegate: (any CallSessionPresentingDelegate)?
    /// Holds the window of this session and the transition snapshot handed over with the failure page.
    let windowCoordinator = CallWindowTransitionCoordinator()
    /// Page shared by join waiting and in-call; the timer is kept when switching to the popup.
    var meetingViewController: GroupCallingViewController?
    /// Full-screen page of the group invitation.
    var waitingViewController: GroupCallWaitingViewController?
    /// Incoming call popup of the group invitation.
    var waitingPopup: GroupCallWaitingPopupView?
    /// Shrunk popup of a joined group session.
    var callingPopup: GroupCallingPopupView?
    /// Current group ID, used only to build the page.
    var groupID: String?
    /// Business identity of the current inviter, used to show the group invitation.
    var inviter: String?
    /// This device's identity, used for the group member list and mirroring.
    var localPubkey: String?
    /// Button state while answering.
    var isAccepting = false
    /// Whether the timer has started, to prevent repeated member callbacks from resetting the duration.
    private(set) var hasStartedDuration = false
    /// Member data provided by the Session; data is kept when the page is hidden, and video stops showing.
    private(set) var members: [GroupCallingMainMemberModel] = []
    /// A placeholder for this device used only on the call page while the callee is joining; not written back to the Session list.
    var joiningLocalMember: GroupCallingMainMemberModel?
    /// Whether the call shrunk popup is currently shown.
    var isShowingPopup = false
    /// Marks this page, to prevent a picker result from affecting the next call.
    private(set) var presentationID = UUID()

    // MARK: - CallSessionPresenting

    /// Shows the group invitation; a system incoming call only caches display data.
    func showIncoming(context: CallSessionContext, members: [CallActiveMember], showsPopup: Bool) {
        clear()
        groupID = context.conversationID
        inviter = context.invitation?.inviterPubkey ?? context.localPubkey
        self.localPubkey = context.localPubkey
        updateMemberSnapshot(members)
        if showsPopup {
            showWaitingPopup()
        }
    }

    /// Updates the waiting page list, keeping the full-screen/popup and invite button state.
    func updateMemberSnapshot(_ snapshotMembers: [CallActiveMember]) {
        let models = snapshotMembers.map { member in
            makeMember(pubkey: member.userPubkey, status: member.status == .alreadyInRoom ? .calling : .waiting)
        }
        members = models
        refreshMemberViews()
    }

    /// Disables the answer button and shows the loading animation, kept when switching to the popup.
    func beginAccepting() {
        isAccepting = true
        waitingPopup?.startAcceptingAnimation()
        waitingPopup?.acceptButton.isUserInteractionEnabled = false
        waitingViewController?.controlView.startAcceptingAnimation()
        waitingViewController?.controlView.acceptButton.isUserInteractionEnabled = false
    }

    /// Shows the create or join waiting page; there may be no callID yet.
    func showJoining(context: CallSessionContext, members: [CallActiveMember]) {
        updateLocalJoiningPlaceholder(context: context)
        showMeeting(
            groupID: context.conversationID,
            localPubkey: context.localPubkey,
            inviter: context.invitation?.inviterPubkey ?? context.localPubkey,
            members: members
        )
        updateMediaControls(context.mediaSettings)
    }

    /// Converts the room data into the existing group page model in one place.
    func updateRoom(_ room: CallRoomMembers, context: CallSessionContext, localSource: StreamCallVideoSource?) {
        updateLocalJoiningPlaceholder(context: context)
        let usesStreamLocalSource = context.localPhase.allowsMediaControl
        // After Stream joined, stop the independent capture first, then bind the SDK track.
        if usesStreamLocalSource {
            updateLocalCameraPreview(context: context)
        }
        let displayedLocalSource = usesStreamLocalSource && context.mediaSettings.cameraEnabled
            ? localSource
            : nil
        updateMembers(
            room.displayed,
            participants: Array(room.participants.values),
            localPubkey: context.localPubkey,
            localSource: displayedLocalSource,
            settings: context.mediaSettings
        )
        // Before joining, finish layout of the local member container first, then put the local preview into the current container.
        if !usesStreamLocalSource {
            updateLocalCameraPreview(context: context)
        }
    }

    /// Starts the timer only once after connecting; member changes and popup switches do not restart timing.
    func showConnected() {
        guard hasStartedDuration == false, let meetingViewController else {
            return
        }
        hasStartedDuration = true
        meetingViewController.beginCalling()
    }

    /// Shows members by the display list, adding video and microphone state from the Stream session.
    func updateMembers(_ displayMembers: [CallActiveMember], participants: [StreamCallParticipant],
                       localPubkey: String, localSource: StreamCallVideoSource?, settings: CallMediaSettings) {
        // When the same user joins multiple times, take the audio/video data of the first one in sessionId order.
        var participantsByPubkey: [String: StreamCallParticipant] = [:]
        for participant in participants.sorted(by: { $0.sessionID < $1.sessionID })
            where participantsByPubkey[participant.userPubkey] == nil {
            participantsByPubkey[participant.userPubkey] = participant
        }
        members = displayMembers.map { item in
            var member = makeMember(pubkey: item.userPubkey,
                                    status: item.status == .alreadyInRoom ? .calling : .waiting)
            // The waiting state keeps its animation; media callbacks must not display a waiting item from the snapshot as in-call.
            guard item.status == .alreadyInRoom else {
                return member
            }
            if item.userPubkey == localPubkey {
                member.videoSource = localSource
                member.microphoneEnabled = settings.microphoneEnabled
                member.isMirrored = settings.cameraPosition == .front
            } else if let participant = participantsByPubkey[item.userPubkey] {
                member.videoSource = participant.videoSource
                member.microphoneEnabled = participant.microphoneEnabled
            }
            return member
        }
        refreshMemberViews()
    }

    /// Syncs the Session's audio/video settings to the call page.
    func updateMediaControls(_ settings: CallMediaSettings) {
        meetingViewController?.controlView.microEnable = settings.microphoneEnabled
        meetingViewController?.controlView.cameraEnable = settings.cameraEnabled
        meetingViewController?.controlView.audioDevice = settings.audioDevice
        callingPopup?.enableVoice = settings.microphoneEnabled
        callingPopup?.enableVideo = settings.cameraEnabled
        meetingViewController?.navigationBar.cameraButton.isHidden = !settings.cameraEnabled
        if let localPubkey, let index = members.firstIndex(where: { $0.pubkey == localPubkey }) {
            // Control actions update the local model first, to avoid showing an old mute or mirror state while waiting for the SDK callback.
            members[index].microphoneEnabled = settings.microphoneEnabled
            members[index].isMirrored = settings.cameraPosition == .front
            refreshMemberViews()
        }
    }

    /// Updates the invite button by the current call state, staying hidden while ending.
    func updateInviteAvailability() {
        let session = NewCallService.shared?.sessionController
        let isJoined = session?.joinedGroupID != nil
        let canInviteMembers = isJoined && session?.runtime?.inviteTask == nil
        meetingViewController?.navigationBar.addMemberButton.isHidden = !isJoined
        meetingViewController?.navigationBar.addMemberButton.isUserInteractionEnabled = canInviteMembers
    }

    /// Stops and clears this timing; a late refresh must not enter the next call.
    func stopDuration() {
        meetingViewController?.navigationBar.stopTimer()
        meetingViewController?.navigationBar.duration = nil
        hasStartedDuration = false
    }

    /// Cleans up all group pages, timers and video tracks.
    func clear() {
        presentationID = UUID()
        stopDuration()
        members = []
        joiningLocalMember = nil
        meetingViewController?.mainView.mainVideoView.clear()
        meetingViewController?.mainView.updateMembers(members: [])
        meetingViewController?.mainView.removeCameraView()
        meetingViewController = nil
        waitingViewController = nil
        waitingPopup?.removeFromSuperview()
        waitingPopup = nil
        callingPopup?.removeFromSuperview()
        callingPopup = nil
        // After the page and media are unbound, release in one place the window still held by the current Presenter.
        windowCoordinator.reset()
        groupID = nil
        localPubkey = nil
        inviter = nil
        isAccepting = false
        isShowingPopup = false
    }
}

private extension CallGroupViewManager {
    /// Updates the group page's independent camera preview by this device's join phase.
    ///
    /// `waitingRemote` and `connected` mean Stream has confirmed this device joined, so at this point
    /// `AVCaptureSession` must be stopped, and the local member model then binds the Stream SDK track.
    func updateLocalCameraPreview(context: CallSessionContext) {
        let settings = context.mediaSettings
        let previewEnabled = settings.cameraEnabled && !context.localPhase.allowsMediaControl
        meetingViewController?.mainView.updateCameraPreview(
            enabled: previewEnabled,
            cameraPosition: settings.cameraPosition
        )
    }
}
