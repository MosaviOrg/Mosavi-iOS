//
//  CallSessionController+Ending.swift
//  MOSS
//

import MossClientUI
import Foundation
import MossClientNet
import UIKit

/// Orchestrates the call end flow: an active end notifies the server independently and leaves immediately, while a passive end only completes the local leave.
/// After media finishes, the Runtime is released in one place; the end-call API result does not take part in the local state machine, and server end events are interpreted by the EndEvent extension.
extension CallSessionController {
    /// Active hang-up, answer failure and remote leave recheck all notify the server in one place and immediately run leave → cleanup.
    func endCurrentCall(reason: CallSessionEndReason) {
        guard let current = runtime, isCurrent(current) else {
            return
        }
        // Only a valid session handles end feedback once; a cancel without a callID also needs the reason recorded.
        handleEndReason(reason, context: current.context)
        guard let callID = current.context.callID else {
            reset()
            return
        }
        prepareEnding(current)
        notifyServerCallEnded(callID: callID)
        // Stay in the same MainActor call stack as cancelling the join, so the existing Stream Call enters leaving first,
        // preventing the cancelled join branch from clearing the Call first and leaving a media session that is still sending audio.
        leaveMediaAndFinishEnding(current)
    }

    /// Sends the end-call API as an independent best-effort notification; the response does not read or update any local call state.
    /// - Parameter callID: The old call ID fixed when the notification task was created.
    func notifyServerCallEnded(callID: String) {
        // The Controller's API service does not change on account switch; the task directly captures the old account service of this instance.
        let service = apiService
        // The task is not saved in the Runtime; page cleanup, calling again and account switch neither wait for nor cancel this notification.
        Task { [service, callID] in
            do {
                try await service.endCall(callID: callID)
            } catch {
                // The end-call API is only used to notify the server; on failure only log, with no retry and no effect on the client state machine.
                CallELog("CallSessionController end notification failed: \(callID), error: \(error)")
            }
        }
    }

    /// Shows a prompt by end reason, and records the call ID and reason.
    private func handleEndReason(_ reason: CallSessionEndReason, context: CallSessionContext) {
        var additionalInfo: String?
        switch reason {
        case .credentialMismatch:
            MSAlert.callAcceptFailed()
        case .acceptRequestFailed(let error):
            error.showApiErrorToast()
        case .joinDeadlineExceeded:
            MSAlert.callAcceptFailed()
        case .sdkError(let error):
            additionalInfo = "sdkError=\(error)"
            // Show a readable description of the join error, so the user understands the failure reason.
            MSAlert.showCallToast(title: error.localizedDescription)
        case .outgoingRingingTimeout:
            // The call window is about to be destroyed, so attach the prompt directly to the App's main page to avoid it being hidden with the call window.
            MSAlert.showToast(
                from: UIApplication.mainWindow()?.rootViewController,
                title: "call_timeout_retry_tip".localized
            )
        case .userRequested, .permissionDenied, .systemAudioActivationFailed,
             .systemCallEnded, .systemCallReportFailed, .remoteMembersLeft:
            break
        }
        CallILog(
            "CallSessionController ending: reason=\(reason.reasonName), localSessionID=\(context.localSessionID), callID=\(context.callID ?? "none"), additionalInfo=\(additionalInfo ?? "none")"
        )
    }

    /// When the server has ended the call or this device has left the room, no end request is sent.
    func beginPassiveEnding(current: CallSessionRuntime) {
        guard isCurrent(current) else {
            return
        }
        prepareEnding(current)
        guard current.media.requiresLeaveCompletion else {
            finishEnding(current)
            return
        }
        // A passive business terminal state does not send the end-call API, and directly waits for the common wrap-up of media leave.
        leaveMediaAndFinishEnding(current)
    }

    /// Cleans up the original Runtime after leave handling ends.
    func finishEnding(_ current: CallSessionRuntime) {
        guard runtime === current else {
            current.media.cleanup()
            return
        }
        reset()
    }

    /// Waits for media to leave; if the SDK has already finished leaving, releases the original Runtime directly.
    private func leaveMediaAndFinishEnding(_ current: CallSessionRuntime) {
        if current.media.hasCompletedLeave {
            finishEnding(current)
        } else {
            // After callEnded is received and the client is disconnected, call back into the Session for wrap-up.
            current.media.leave()
        }
    }

    /// Cancels unfinished operations and timers, and requests background time for media leave.
    private func prepareEnding(_ current: CallSessionRuntime) {
        // Stop network monitoring first, so a normal hang-up does not trigger a poor network prompt.
        current.media.stopNetworkQualityMonitoring()
        beginSystemCallEndingTask()
        current.cancelOperations()
        deadlineScheduler.cancelAll()
        transition(to: .ending)
        ringtonePlayer.stop()
        current.presenter.stopDuration()
        current.presenter.updateInviteAvailability()
        if let callID = current.context.callID {
            endSystemCall(callID: callID)
        }
        publishGroupPresentationIfChanged()
    }
}
