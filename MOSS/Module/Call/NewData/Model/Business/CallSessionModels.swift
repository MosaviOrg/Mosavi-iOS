//
//  CallSessionModels.swift
//  MOSS
//

import Foundation
import MossClientDB

/// Caller or callee; determines the ringtone and page display.
enum CallRole: Equatable {
    case caller
    case callee
}

/// Local call phase; for server state see CallServiceState, and for whether in the room see media.isJoined.
/// Phase transitions are controlled by the SessionController flows.
enum CallLocalPhase: Equatable {
    /// Used for external state mapping when there is no Runtime.
    case idle
    /// Permissions, media resource preparation, or waiting for the answer request to return; shared by different entry points.
    case preparing
    /// The caller has shown the waiting page and is waiting for the create-call result.
    case creating
    /// Waiting for the user to answer, still subject to the incoming invitation expiry.
    case incomingRinging
    /// Credentials obtained; waiting for system audio activation (if applicable) and Stream join.
    case joining
    /// This device has joined, and no other user has actually joined the room yet.
    case waitingRemote
    /// Timing starts once another user is first observed in the room; later changes in headcount do not revert the phase.
    case connected
    /// Stops accepting regular operations and waits for the end request and media leave to complete.
    case ending

    /// Converts the local phase to the existing chat state.
    var callStatus: CallStatus {
        switch self {
        case .idle:
            return .free
        case .connected:
            return .calling
        default: return .waiting
        }
    }

    /// Only phases after this device is in the room allow submitting media operations.
    var allowsMediaControl: Bool { self == .waitingRemote || self == .connected }
}

/// Incoming call invitation info.
struct CallInvitation {
    /// The inviter is used for display only and is not used to verify the identity of media participants.
    let inviterPubkey: String
    /// Invitation expiry time specified by the server; after expiry it can no longer be answered.
    var deadlineAt: Int64?
}

extension CallSnapshot {
    /// Extracts the incoming call invitation from the current snapshot; a group invitation must include an expiry time.
    var callInvitation: CallInvitation? {
        switch chatType {
        case .dm:
            guard let callerPubkey, !callerPubkey.isEmpty else {
                return nil
            }
            return CallInvitation(inviterPubkey: callerPubkey, deadlineAt: ringDeadlineAt)
        case .group:
            guard let inviterPubkey, !inviterPubkey.isEmpty, let inviteDeadlineAt else {
                return nil
            }
            return CallInvitation(inviterPubkey: inviterPubkey, deadlineAt: inviteDeadlineAt)
        default:
            return nil
        }
    }
}

/// Local session state shared by DM and group; holds no pages, media client or async tasks.
struct CallSessionContext {
    /// Distinguishes each local call, preventing old request results from affecting a new call.
    let localSessionID: UUID
    /// Empty until the create-call API returns.
    var callID: String?
    /// The peer pubkey for a DM, the group ID for a group call.
    let conversationID: String
    /// Chat type; determines request, page and permission check behavior.
    let chatType: ChatType
    /// The user logged in to this process.
    let localPubkey: String
    /// Whether this call is as caller or callee.
    let role: CallRole
    /// DM peer profile, independent of the members actually in the room.
    let peerPubkey: String?
    /// Display and deadline info of the incoming invitation; empty when joining actively.
    var invitation: CallInvitation?
    /// The create-call API uses the request value and the answer API uses the response value, independent of the camera toggle.
    var isVideo: Bool
    /// This device's UI and media phase.
    var localPhase: CallLocalPhase
    /// The audio/video settings currently chosen by the user, for page display and Stream sync.
    var mediaSettings: CallMediaSettings
    /// Only a real Push can bind a system record.
    var usesSystemCall = false

    // MARK: - Session Matching

    /// Letter case of the system UUID does not affect matching of the same call; other IDs are compared as-is.
    func matchesCall(_ otherCallID: String) -> Bool {
        guard let callID else {
            return false
        }
        if callID == otherCallID {
            return true
        }
        guard let currentUUID = UUID(uuidString: callID), let incomingUUID = UUID(uuidString: otherCallID) else {
            return false
        }
        return currentUUID == incomingUUID
    }

    // MARK: - Media Settings

    /// Group calls and video DMs need camera permission; voice DMs only need microphone permission.
    var requiresCameraPermission: Bool { chatType == .group || isVideo }

    /// The caller keeps the Stream microphone off while joining and waiting for the other party.
    var shouldKeepMicrophoneOffUntilConnected: Bool {
        guard role == .caller else {
            return false
        }
        return localPhase == .joining || localPhase == .waitingRemote
    }

    /// Builds the settings submitted to Stream; while the caller waits for the other party, only the microphone in the submitted value is turned off.
    /// The microphone choice saved by the page is kept and used after connecting.
    var mediaSettingsForStream: CallMediaSettings {
        var settings = mediaSettings
        if shouldKeepMicrophoneOffUntilConnected {
            settings.microphoneEnabled = false
        }
        return settings
    }
}
