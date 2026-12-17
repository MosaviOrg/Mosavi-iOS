//
//  CallToastPresenter.swift
//  MOSS
//

import MossClientUI
import Foundation
import MossClientDB
import MossKit
import UIKit

/// Shows call prompts and group invitation feedback, using local nicknames to build the text when needed.
@MainActor
enum CallToastPresenter {
    /// Text chosen on the group call caller side by the number of busy members.
    private enum GroupBusyKey: String {
        case single = "call_group_member_busy_single"
        case partial = "call_group_member_busy_partial"
        case all = "call_group_member_busy_other"
    }

    /// Shows the end reason attached to a WebSocket event.
    /// - Parameter title: The original text sent by the server, with no localization, trimming or default handling.
    static func showEndReason(_ title: String) {
        // A call event may be followed immediately by cleanup of the call window, so attach the Toast to the App's main page to keep the prompt from being hidden with the window.
        MSAlert.showToast(from: UIApplication.mainWindow()?.rootViewController, title: title)
    }

    /// Parses the server text by business code and shows it; if the text or parameters are invalid, only logs.
    static func show(_ payload: CallToastPayload) {
        guard let code = CallToastCode(rawValue: payload.code) else {
            // An unknown code has no clear parameter protocol, so placeholders cannot be safely replaced.
            CallDLog("CallToastPresenter ignored unsupported code: \(payload.code), callID: \(payload.callID)")
            return
        }

        let title: String
        switch code {
        case .plainText:
            // Fixed code 1 is guaranteed to be plain text needing no extra parsing, so use the server text directly.
            title = payload.toastText
        case .voiceRequest, .videoRequest:
            guard let callerPubkey = payload.params.callerPubkey else {
                CallELog("CallToastPresenter missing callerPubkey, callID: \(payload.callID), code: \(payload.code)")
                return
            }
            // DM text replaces all unified placeholders with the local alias or nickname.
            let name = UserMetadataOpr.shared.findAliasUserName(pubkey: callerPubkey)
            title = payload.toastText.replacingOccurrences(of: "@@", with: name)
        case .groupInviteBusy:
            guard let groupID = payload.params.groupId, let inviterPubkey = payload.params.inviterPubkey else {
                CallELog("CallToastPresenter missing groupId or inviterPubkey, callID: \(payload.callID)")
                return
            }
            // Group text replaces all unified placeholders with the group member's nickname.
            let name = GroupMemberOpr.shared.findGroupUserName(groupId: groupID, pubkey: inviterPubkey)
            title = payload.toastText.replacingOccurrences(of: "@@", with: name)
        }

        MSAlert.showCallToast(title: title)
    }

    /// Shows the prompt for group invitation failed members returned by the create-call API or the group-invite API.
    /// - Parameters:
    ///   - incompatibleMembers: Members who could not join this time due to version incompatibility.
    ///   - busyMembers: Members who could not join this time because they were busy.
    ///   - invitedMemberCount: Number of invitees actually submitted to the API this time, used to distinguish some members busy from all members busy.
    ///   - groupID: Current group ID, used to read the display names of busy members.
    static func showGroupInviteFeedback(
        incompatibleMembers: [String]?,
        busyMembers: [String]?,
        invitedMemberCount: Int,
        groupID: String
    ) {
        if incompatibleMembers?.isEmpty == false {
            // The version-incompatible prompt takes precedence over busy; when matched, busy member feedback in the same response is ignored.
            MSAlert.showGroupPartialVersionIncompatibleAlert()
        } else {
            // Only when there are no version-incompatible members, show the prompt for members who could not join this time because they were busy.
            showGroupBusyMembers(
                busyMembers,
                invitedMemberCount: invitedMemberCount,
                groupID: groupID
            )
        }
    }

    /// Identifies the all-members version-incompatible error of the group-invite API and shows the group call confirmation dialog.
    /// - Parameter error: The request error returned by the group-invite API.
    /// - Returns: Whether the dialog has been shown through the 8615/8616 version-incompatible flow.
    static func showGroupInviteVersionIncompatibleAlertIfNeeded(_ error: Error) -> Bool {
        guard let responseCode = error.mossApiCode else {
            return false
        }
        // Group invitations accept the two version-incompatible error codes; the dialog uses fixed localized text and does not consume the response msg.
        switch responseCode {
        case .calleeVersionIncompatible, .inviteesVersionIncompatible:
            // No wrap-up callback is passed, so the confirm button only closes the dialog and does not end the current call.
            MSAlert.showGroupAllVersionIncompatibleAlert()
            return true
        default:
            return false
        }
    }

    /// Shows the busy member prompt on the group call caller side.
    /// - Parameters:
    ///   - pubkeys: Busy members returned this time by the create-call API or the group-invite API.
    ///   - invitedMemberCount: Number of invitees actually submitted to the API this time, used to judge whether all members are busy.
    ///   - groupID: Used to look up a single member's group nickname from the group profile.
    private static func showGroupBusyMembers(
        _ pubkeys: [String]?,
        invitedMemberCount: Int,
        groupID: String
    ) {
        guard let pubkeys, pubkeys.isEmpty == false else {
            return
        }

        let title: String
        if pubkeys.count == 1, let pubkey = pubkeys.first {
            // A single-person prompt uses the group nickname, consistent with the member display in the group.
            let name = GroupMemberOpr.shared.findGroupUserName(groupId: groupID, pubkey: pubkey)
            title = String(format: GroupBusyKey.single.rawValue.localized, name)
        } else if pubkeys.count == invitedMemberCount {
            // When all of multiple invitees this time are busy, use "other members" to cover all invitees.
            title = GroupBusyKey.all.rawValue.localized
        } else {
            // When only some invitees are busy, explicitly tell that the remaining members can still join.
            title = GroupBusyKey.partial.rawValue.localized
        }
        MSAlert.showCallToast(title: title)
    }
}
