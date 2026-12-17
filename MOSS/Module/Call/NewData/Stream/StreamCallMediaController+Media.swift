//
//  StreamCallMediaController+Media.swift
//  MOSS
//

import MossClientUI
import Combine
import Foundation
import MossKit
import StreamVideo

@MainActor
extension StreamCallMediaController {
    // MARK: - Participants

    /// Republishes the current local video source and remote participants, to refresh the page after the network recovers.
    func refreshJoinedParticipants() {
        guard isJoined, let call else {
            return
        }
        publishLocalParticipant(call.state.localParticipant)
        publishParticipants(call.state.participants)
    }

    // MARK: - Network Quality

    /// After connecting, monitors this device's network; for DMs also monitors the peer's network.
    func startNetworkQualityMonitoring() {
        guard isJoined, !isClosed else {
            return
        }
        monitorsNetworkQuality = true
        publishLocalNetworkQuality()
        publishRemoteNetworkQuality()
    }

    /// Stops quality callbacks and clears deduplication state.
    func stopNetworkQualityMonitoring() {
        monitorsNetworkQuality = false
        localNetworkIsPoor = false
        remoteNetworkIsPoor = false
    }

    // MARK: - Stream State Subscriptions

    /// Subscribes to leave and member state of the current Call; Stream ringing/Push/CallKit are not enabled.
    func subscribe(to call: Call) {
        // callEnded is the completion signal the SDK provides after clearing activeCall and switching to idle. Active and passive leave
        // share one listener scoped to the exact Call instance, so the intermediate states of activeCall are no longer observed.
        startObservingCallEnded(for: call)

        call.state.$participants
            .receive(on: DispatchQueue.main)
            .sink { [weak self, weak call] participants in
                guard let self, let call, self.owns(call), self.isJoined else {
                    return
                }
                self.publishParticipants(participants)
                self.publishRemoteNetworkQuality()
            }
            .store(in: &cancellables)

        call.state.$localParticipant
            .receive(on: DispatchQueue.main)
            .sink { [weak self, weak call] participant in
                guard let self, let call, self.owns(call), self.isJoined else {
                    return
                }
                self.publishLocalParticipant(participant)
                self.publishLocalNetworkQuality()
            }
            .store(in: &cancellables)
    }

    /// Converts the Stream remote member list into join, update and leave events for the Session.
    private func publishParticipants(_ streamParticipants: [CallParticipant]) {
        guard let call else {
            return
        }
        let localSessionID = call.state.sessionId
        var latest: [String: StreamCallParticipant] = [:]
        for participant in streamParticipants where participant.sessionId != localSessionID {
            let mediaParticipant = makeMediaParticipant(from: participant)
            latest[mediaParticipant.sessionID] = mediaParticipant
            if participants[mediaParticipant.sessionID] == nil {
                delegate?.streamCallMediaController(self, participantDidJoin: mediaParticipant)
            } else if participants[mediaParticipant.sessionID] != mediaParticipant {
                delegate?.streamCallMediaController(self, participantDidUpdate: mediaParticipant)
            }
        }
        for sessionID in participants.keys where latest[sessionID] == nil {
            if let participant = participants[sessionID] {
                delegate?.streamCallMediaController(self, participantDidLeave: participant)
            }
        }
        participants = latest
    }

    /// Wraps the current tracks of the Stream local participant and notifies the page.
    private func publishLocalParticipant(_ participant: CallParticipant?) {
        let source: StreamCallVideoSource?
        if let participant, participant.shouldDisplayTrack {
            source = StreamCallVideoSource(participant: participant)
        } else {
            source = nil
        }
        delegate?.streamCallMediaController(self, localVideoSourceDidUpdate: source)
    }

    /// Converts remote participant identity, tracks and microphone state.
    private func makeMediaParticipant(from participant: CallParticipant) -> StreamCallParticipant {
        let source: StreamCallVideoSource?
        if participant.shouldDisplayTrack {
            source = StreamCallVideoSource(participant: participant)
        } else {
            source = nil
        }
        return StreamCallParticipant(
            sessionID: participant.sessionId,
            userPubkey: participant.user.id,
            videoSource: source,
            microphoneEnabled: participant.hasAudio
        )
    }

    /// Logs when this device's network quality changes and shows a prompt when it gets worse.
    private func publishLocalNetworkQuality() {
        guard monitorsNetworkQuality, let call else {
            return
        }
        // Only .poor counts as a bad network; with no local data yet, treat it as false.
        let localQuality = call.state.localParticipant?.connectionQuality
        let localIsPoor = localQuality == .poor
        if localNetworkIsPoor != localIsPoor {
            CallILog(
                "StreamCallMediaController local network quality changed, callID: \(call.cId), " +
                    "quality: \(String(describing: localQuality)), poor: \(localIsPoor)"
            )
            localNetworkIsPoor = localIsPoor
            if localIsPoor {
                MSAlert.showCallToast(title: "call_network_self_poor_tip".localized)
            }
        }
    }

    /// Logs when the DM peer's network quality changes and shows a prompt when it gets worse.
    private func publishRemoteNetworkQuality() {
        guard monitorsNetworkQuality, let call,
              NewCallService.shared?.sessionController?.context?.chatType == .dm else {
            return
        }
        // Exclude this device and same-account members, and only judge whether the peer's network is bad.
        let isPoor = call.state.participants.contains { participant in
            participant.sessionId != call.state.sessionId &&
                participant.user.id != streamVideo?.user.id &&
                participant.connectionQuality == .poor
        }
        guard remoteNetworkIsPoor != isPoor else {
            return
        }
        CallILog("StreamCallMediaController remote network quality changed, callID: \(call.cId), poor: \(isPoor)")
        remoteNetworkIsPoor = isPoor
        if isPoor {
            MSAlert.showCallToast(title: "call_network_peer_poor_tip".localized)
        }
    }
}
