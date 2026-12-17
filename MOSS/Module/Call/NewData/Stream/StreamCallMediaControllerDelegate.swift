//
//  StreamCallMediaControllerDelegate.swift
//  MOSS
//

import Foundation

/// Notifies the Session of Stream join/leave, member, video and audio output changes.
@MainActor
protocol StreamCallMediaControllerDelegate: AnyObject {
    /// This device has finished joining the Stream call.
    func streamCallMediaControllerDidJoin(_ controller: StreamCallMediaController)

    /// A remote Stream session has joined the room.
    func streamCallMediaController(
        _ controller: StreamCallMediaController,
        participantDidJoin participant: StreamCallParticipant
    )

    /// The video or microphone state of a remote Stream session has changed.
    func streamCallMediaController(
        _ controller: StreamCallMediaController,
        participantDidUpdate participant: StreamCallParticipant
    )

    /// A remote Stream session has left the room.
    func streamCallMediaController(
        _ controller: StreamCallMediaController,
        participantDidLeave participant: StreamCallParticipant
    )

    /// The local video source has changed.
    func streamCallMediaController(
        _ controller: StreamCallMediaController,
        localVideoSourceDidUpdate source: StreamCallVideoSource?
    )

    /// This device has left the Stream call and finished disconnecting the Stream client.
    func streamCallMediaControllerDidLeaveCall(_ controller: StreamCallMediaController)

    /// The current system audio output has changed.
    func streamCallMediaController(
        _ controller: StreamCallMediaController,
        audioDeviceDidChange device: CallAudioDevice
    )
}
