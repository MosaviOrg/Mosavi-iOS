//
//  CallMediaModels.swift
//  MOSS
//

import Foundation
import StreamVideo

/// Output device type used by the call page and the system audio route.
enum CallAudioDevice: Equatable {
    /// Bluetooth headset or Bluetooth speaker.
    case bluetooth
    /// Device speaker.
    case speakerphone
    /// Wired headphones or other external device.
    case wired
    /// Device earpiece.
    case earpiece
}

/// Call camera orientation.
enum CallCameraPosition: Equatable {
    case front
    case back
}

/// Stream participant snapshot renderable by the page layer.
struct StreamCallVideoSource: Equatable {
    /// SDK participant snapshot; its current video track is read when rendering.
    let participant: CallParticipant

    /// Only compares the state needed for rendering, to avoid unrelated fields such as volume causing the page to rebind tracks frequently.
    static func == (lhs: StreamCallVideoSource, rhs: StreamCallVideoSource) -> Bool {
        lhs.participant.sessionId == rhs.participant.sessionId &&
            lhs.participant.track === rhs.participant.track &&
            lhs.participant.shouldDisplayTrack == rhs.participant.shouldDisplayTrack
    }
}

/// Audio/video settings currently chosen by the user.
struct CallMediaSettings {
    /// Whether the microphone is enabled.
    var microphoneEnabled: Bool
    /// Whether the camera is enabled.
    var cameraEnabled: Bool
    /// Camera orientation.
    var cameraPosition: CallCameraPosition
    /// Current audio output device.
    var audioDevice: CallAudioDevice

    /// Creates the media configuration.
    init(
        microphoneEnabled: Bool = true,
        cameraEnabled: Bool,
        cameraPosition: CallCameraPosition = .front,
        audioDevice: CallAudioDevice = .earpiece
    ) {
        self.microphoneEnabled = microphoneEnabled
        self.cameraEnabled = cameraEnabled
        self.cameraPosition = cameraPosition
        self.audioDevice = audioDevice
    }
}

/// Stable snapshot of a Stream participant at the business layer.
struct StreamCallParticipant: Equatable {
    /// Stream sessionId of the current joined instance.
    let sessionID: String
    /// Stream user ID, same as the business user pubkey.
    let userPubkey: String
    /// Video source of the current participant available for rendering.
    let videoSource: StreamCallVideoSource?
    /// Whether an enabled microphone track currently exists, for showing the mute state of group members.
    let microphoneEnabled: Bool
}
