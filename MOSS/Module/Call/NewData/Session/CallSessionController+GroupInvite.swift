//
//  CallSessionController+GroupInvite.swift
//  MOSS
//

import Foundation

extension CallSessionController {
    /// Members can be invited only after this device joins; no duplicate sends before the previous invitation completes.
    func inviteGroupMembers(_ pubkeys: [String]) {
        guard let current = runtime, isCurrent(current), current.context.localPhase.allowsMediaControl,
              current.media.isJoined, current.inviteTask == nil, let callID = current.context.callID else {
            return
        }
        let joined = current.members.remotePubkeys(excluding: current.context.localPubkey).union([current.context.localPubkey])
        let invitees = Array(Set(pubkeys.filter { !$0.isEmpty && !joined.contains($0) })).sorted()
        guard !invitees.isEmpty else {
            return
        }
        // The group-invite API uses the same original names as call creation, for the server to generate the invitation and cancel pushes.
        let names = callRequestNames(groupID: current.context.conversationID)
        let params = InviteCallParams(username: names.username, groupName: names.groupName, invitees: invitees)
        current.inviteTask = Task { [weak self, weak current] in
            guard let self, let current, isCurrent(current), !Task.isCancelled else {
                return
            }
            do {
                let result = try await apiService.inviteMembers(callID: callID, params: params)
                guard isCurrent(current), !Task.isCancelled else {
                    return
                }
                // The result of this invitation is only used for prompts; the member list keeps converging through versioned snapshots.
                CallToastPresenter.showGroupInviteFeedback(
                    incompatibleMembers: result.incompatibleMembers,
                    busyMembers: result.busyMembers,
                    invitedMemberCount: invitees.count,
                    groupID: current.context.conversationID
                )
                CallILog("CallSessionController invitation completed: \(callID)")
            } catch {
                guard isCurrent(current), !Task.isCancelled else {
                    return
                }
                // Version incompatibility of all members only prompts the inviter, and the current group call continues.
                if !CallToastPresenter.showGroupInviteVersionIncompatibleAlertIfNeeded(error) {
                    error.showApiErrorToast()
                }
            }
            current.inviteTask = nil
            current.presenter.updateInviteAvailability()
        }
        current.presenter.updateInviteAvailability()
    }
}
