//
//  CallSessionEndReason.swift
//  MOSS
//

import Foundation

/// Reason for a local active end, from which the Session Controller decides the prompt or log.
enum CallSessionEndReason {
    /// The user cancelled, declined or hung up on the App page.
    case userRequested
    /// The media permission required for the incoming call was denied.
    case permissionDenied
    /// The call identifier of the response credentials does not match the current session.
    case credentialMismatch
    /// The answer API call or active join failed; the original error is kept for the prompt.
    case acceptRequestFailed(Error)
    /// This device did not finish joining within the deadline set by the server.
    case joinDeadlineExceeded
    /// Waiting for system call audio activation failed.
    case systemAudioActivationFailed
    /// Received the end callback of the system call.
    case systemCallEnded
    /// Ends a session that has already entered the answer or call flow after a system report failure.
    case systemCallReportFailed
    /// When the caller ringback deadline is reached, no other user has actually joined the room.
    case outgoingRingingTimeout
    /// The recheck after leaving confirms there are no other in-room or pending-join members.
    case remoteMembersLeft
    /// Other internal SDK error; the original error is kept for logging.
    case sdkError(Error)

    /// Fixed name of the end reason for log searching; does not include associated error content.
    var reasonName: String {
        switch self {
        case .userRequested:
            return "userRequested"
        case .permissionDenied:
            return "permissionDenied"
        case .credentialMismatch:
            return "credentialMismatch"
        case .acceptRequestFailed:
            return "acceptRequestFailed"
        case .joinDeadlineExceeded:
            return "joinDeadlineExceeded"
        case .systemAudioActivationFailed:
            return "systemAudioActivationFailed"
        case .systemCallEnded:
            return "systemCallEnded"
        case .systemCallReportFailed:
            return "systemCallReportFailed"
        case .outgoingRingingTimeout:
            return "outgoingRingingTimeout"
        case .remoteMembersLeft:
            return "remoteMembersLeft"
        case .sdkError:
            return "sdkError"
        }
    }
}
