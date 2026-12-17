//
//  CallSessionController+SystemCall.swift
//  MOSS
//

import Foundation
import CallKit
import MossClientDB
import UIKit

extension CallSessionController {
    /// Reports a structured VoIP Push, and completes incoming call or cancel handling within the current Controller.
    func handleVoIPPush(
        info: PushMessageVoIPData,
        snapshot: CallSnapshot?,
        pushGroupName: String?,
        completion: @escaping () -> Void
    ) {
        // A cancel push must also be reported with the original UUID; the display name is only used for the real incoming call UI.
        let localizedCallerName = info.type == .INITIATED
            ? resolveCallKitCallerName(snapshot: snapshot, pushGroupName: pushGroupName)
            : nil
        systemCallManager.reportIncoming(info: info, name: localizedCallerName, completion: completion)

        switch info.type {
        case .INITIATED:
            handleVoIPIncoming(info: info, snapshot: snapshot)
        case .CANCEL:
            handleVoIPCancel(info: info, snapshot: snapshot)
        }
    }

    /// When the system identifier cannot be parsed, uses a temporary UUID to complete one CallKit report and ends immediately as failed.
    func reportInvalidVoIPPush(completion: @escaping () -> Void) {
        let fallbackInfo = PushMessageVoIPData(
            type: .INITIATED,
            uuid: UUID().uuidString,
            handle: ""
        )
        systemCallManager.reportIncoming(info: fallbackInfo, name: nil, completion: completion)
        systemCallManager.endCall(callID: fallbackInfo.uuid, reason: .failed)
    }

    /// Ends the specified CallKit system record; when there is no corresponding record the Manager safely ignores it.
    func endSystemCall(callID: String, reason: CXCallEndedReason = .remoteEnded) {
        systemCallManager.endCall(callID: callID, reason: reason)
    }

    /// Only binds records already registered by a real Push; a late Push does not interrupt already established media audio.
    @discardableResult
    func adoptSystemCall(callID: String) -> Bool {
        guard context?.matchesCall(callID) == true, let current = runtime, isCurrent(current),
              systemCallManager.hasActiveCall(callID: callID) else {
            return false
        }
        current.context.usesSystemCall = true
        if current.context.localPhase == .joining || current.context.localPhase.allowsMediaControl {
            ringtonePlayer.stopForMediaSessionHandoff()
            systemCallManager.completeAnswer(callID: callID)
            syncSystemCallMuted(current)
        } else {
            ringtonePlayer.stop()
        }
        return true
    }

    /// Syncs the user's current microphone selection to the existing system record.
    func syncSystemCallMuted(_ current: CallSessionRuntime) {
        guard isCurrent(current), current.context.usesSystemCall,
              current.context.localPhase.allowsMediaControl, let callID = current.context.callID else {
            return
        }
        systemCallManager.setMuted(
            callID: callID,
            isMuted: !current.context.mediaSettings.microphoneEnabled
        )
    }

    /// Requests short background execution time before closing the system record, used only to wait for Stream leave to complete local wrap-up.
    func beginSystemCallEndingTask() {
        guard context?.usesSystemCall == true, systemCallEndingTask == .invalid else {
            return
        }
        systemCallEndingTask = UIApplication.shared.beginBackgroundTask(withName: "Call ending") { [weak self] in
            Task { @MainActor [weak self] in
                self?.endSystemCallEndingTask()
            }
        }
    }

    /// Releases the background task after cleanup completes or the system time expires.
    func endSystemCallEndingTask() {
        guard systemCallEndingTask != .invalid else {
            return
        }
        UIApplication.shared.endBackgroundTask(systemCallEndingTask)
        systemCallEndingTask = .invalid
    }
}

private extension CallSessionController {
    /// Validates the VoIP incoming call snapshot, and binds the already reported system call to the current Session.
    func handleVoIPIncoming(info: PushMessageVoIPData, snapshot: CallSnapshot?) {
        guard let snapshot, isValidIncoming(snapshot) else {
            CallELog("CallSessionController ignored invalid VoIP snapshot: \(info.uuid)")
            systemCallManager.endCall(callID: info.uuid, reason: .failed)
            return
        }
        let usesSystemCall = systemCallManager.hasActiveCall(callID: snapshot.callID)
        applyIncomingSnapshot(snapshot, usesSystemCall: usesSystemCall)
        // When WebSocket arrives first, bind the existing call and do not create a new call for a duplicate Push.
        if adoptSystemCall(callID: snapshot.callID) == false {
            systemCallManager.endCall(callID: snapshot.callID, reason: .unanswered)
        }
    }

    /// Handles a VoIP cancel: first applies the terminal snapshot to converge business pages, then ends this system call record.
    func handleVoIPCancel(info: PushMessageVoIPData, snapshot: CallSnapshot?) {
        if let snapshot {
            // Keep the same order as the WebSocket end event: first close the group presentation, then end the Session by version.
            closeGroupPresentation(snapshot)
            applyEndSnapshot(snapshot)
        } else {
            CallELog("CallSessionController ignored invalid VoIP cancel snapshot: \(info.uuid)")
        }

        // Even if this device has no corresponding Session, the CallKit record just reported must still be ended.
        // If applyEndSnapshot has already written a more specific reason, the Manager keeps the first end reason.
        systemCallManager.endCall(callID: info.uuid, reason: .remoteEnded)
    }

    /// Generates the name used by the CallKit incoming call UI from the local database and Push fallback fields.
    func resolveCallKitCallerName(snapshot: CallSnapshot?, pushGroupName: String?) -> String? {
        guard let snapshot else {
            return nil
        }

        switch snapshot.chatType {
        case .group:
            // A group call must use the groupId in the snapshot, to avoid inferring an invalid group relationship from other fields.
            guard let groupID = snapshot.groupID else {
                return nil
            }
            // Reuse the database's unified query method, which returns the display name in the order of local remark, group name, groupId.
            if let localGroupName = GroupMetadataOpr.shared.findRemarkName(id: groupID) {
                return localGroupName
            }
            // When there is no local group profile, use the Push group name; when the Push also has no valid name, fall back to groupId.
            if let pushGroupName, !pushGroupName.isEmpty {
                return pushGroupName
            }
            return groupID
        case .dm:
            // The query method handles an optional pubkey in one place, and returns the display name in the order of alias, metadata nickname, shortened pubkey.
            return UserMetadataOpr.shared.findAliasUserName(pubkey: snapshot.callerPubkey)
        default:
            // The call protocol currently only supports DM and group chats; other conversation types do not generate a custom name.
            return nil
        }
    }
}

extension CallSessionController: CallSystemCallManagerDelegate {
    /// System and App answers share this entry, without extra checks of invitation deadline or permissions.
    func systemCallDidRequestAnswer(callID: String) -> Bool {
        guard context?.matchesCall(callID) == true, let current = runtime, current.context.usesSystemCall else {
            return false
        }
        switch current.context.localPhase {
        case .incomingRinging:
            acceptIncoming()
            return isCurrent(current) && current.context.localPhase == .preparing
        case .preparing:
            return true
        case .joining, .waitingRemote, .connected:
            systemCallManager.completeAnswer(callID: callID)
            return true
        case .idle, .creating, .ending:
            return false
        }
    }

    /// On system hang-up, runs the same end flow as an App hang-up.
    func systemCallDidRequestEnd(callID: String) {
        guard context?.matchesCall(callID) == true, context?.usesSystemCall == true else {
            return
        }
        endCurrentCall(reason: .systemCallEnded)
    }

    /// On system report failure, cleans up the incoming call; if answering has begun, ends the call.
    func systemCallDidFailToReport(callID: String) {
        guard context?.matchesCall(callID) == true, let current = runtime, current.context.usesSystemCall else {
            return
        }
        if current.context.localPhase == .incomingRinging {
            reset()
        } else {
            endCurrentCall(reason: .systemCallReportFailed)
        }
    }

    /// Syncs the system mute action to the current session.
    func systemCallDidSetMuted(callID: String, isMuted: Bool) -> Bool {
        guard context?.matchesCall(callID) == true, let current = runtime, current.context.usesSystemCall,
              current.media.isJoined, current.context.localPhase.allowsMediaControl else {
            return false
        }
        setMicrophoneEnabled(!isMuted)
        return true
    }
}
