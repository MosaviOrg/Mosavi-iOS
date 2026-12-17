//
//  CallSessionController+GroupPresentation.swift
//  MOSS
//

import Foundation
import MossClientDB

extension CallSessionController {
    /// A valid snapshot requires that I am a group member.
    func isValidGroupSnapshot(_ snapshot: CallSnapshot) -> Bool {
        snapshot.chatType == .group && snapshot.groupID == snapshot.conversationID &&
            GroupMemberOpr.shared.find(groupId: snapshot.conversationID, pubkey: localPubkey) != nil
    }

    /// Updates the group banner, without triggering an incoming call or modifying the call state version.
    func handleGroupBanner(_ snapshot: CallSnapshot) {
        if snapshot.state == .ended || snapshot.state == .failed {
            closeGroupPresentation(snapshot)
            return
        }
        // An empty room still allows members to join through the banner, so continue updating the latest list sent by the server.
        guard isValidGroupSnapshot(snapshot),
              snapshot.state == .active || snapshot.state == .emptyGrace,
              snapshot.members != nil else {
            CallELog("CallSessionController ignored invalid group banner: \(snapshot.callID)")
            return
        }
        updateGroupPresentation(snapshot)
    }

    /// Clears the banner when the group call ends or fails, without checking the list and state version.
    func closeGroupPresentation(_ snapshot: CallSnapshot) {
        guard stateStore.removeGroupPresentation(
            groupID: snapshot.conversationID,
            callID: snapshot.callID
        ) else {
            return
        }
        CallDLog("CallSessionController closed group presentation: \(snapshot.callID), state: \(snapshot.state.rawValue)")
        publishGroupPresentationIfChanged()
    }

    /// Updates the account Store and the current Runtime list by presentation version, without modifying the call state version.
    func updateGroupPresentation(_ snapshot: CallSnapshot) {
        guard stateStore.updateGroupPresentation(snapshot) else {
            return
        }
        CallDLog("CallSessionController applied group member presentation: \(snapshot.callID), version: \(snapshot.stateVersion)")
        applyGroupMemberSnapshot(snapshot)
        publishGroupPresentationIfChanged()
    }

    /// A valid server list only replaces the display, and never overrides the actual Stream members.
    func applyGroupMemberSnapshot(_ snapshot: CallSnapshot) {
        guard let current = runtime, isCurrent(current), current.context.callID == snapshot.callID,
              current.context.conversationID == snapshot.conversationID,
              let members = snapshot.members,
              current.members.apply(members, version: snapshot.stateVersion) else {
            return
        }
        refreshPresentation(current)
    }

    /// Prefers showing the latest list; when there is no list, first shows this device's waiting entry.
    func prepareMemberPresentation(_ current: CallSessionRuntime) {
        if let callID = current.context.callID, let snapshot = stateStore.groupPresentation(callID: callID),
           let members = snapshot.members {
            current.members.apply(members, version: snapshot.stateVersion)
        }
        current.members.seed([CallActiveMember(userPubkey: current.context.localPubkey, status: .joining)])
    }

    /// Generates the group member data for the chat page in the current list order.
    var presentedGroupMembers: [GroupCallInfo] {
        (runtime?.members.displayed ?? []).map {
            GroupCallInfo(pubkey: $0.userPubkey, status: $0.status == .alreadyInRoom ? .calling : .pending)
        }
    }

    /// Whether the group page is already in the room is decided by this device's Stream state, regardless of whether timing has started.
    var joinedGroupID: String? {
        guard let current = runtime, current.context.chatType == .group,
              current.media.isJoined, current.context.localPhase.allowsMediaControl else {
            return nil
        }
        return current.context.conversationID
    }

    /// The current call uses the Runtime list, other groups use the cache; the green icon is shown only after this device joins.
    var groupCallData: GroupCallInfoData {
        var result = makeCachedGroupCallData()
        applyCurrentGroupPresentation(to: &result)
        return result
    }

    /// When already in this group call, opens the existing call page.
    func showJoinedGroupCall(groupID: String) -> Bool {
        guard joinedGroupID == groupID, let current = runtime else {
            return false
        }
        current.presenter.showFullScreen()
        return true
    }

    /// Generates the group member list in cache order, with this account first shown as waiting.
    private func makeCachedGroupCallData() -> GroupCallInfoData {
        var result: GroupCallInfoData = [:]
        for (groupID, snapshot) in stateStore.groupPresentations {
            guard GroupMemberOpr.shared.find(groupId: groupID, pubkey: localPubkey) != nil else {
                continue
            }
            // members needs ordering
            var members: [GroupCallInfo] = []
            var seen: Set<String> = []
            for member in snapshot.members ?? [] where seen.insert(member.userPubkey).inserted {
                // The same account may be on a call on another device; whether this device has joined must be checked separately.
                let status: GroupCallInfo.Status = member.userPubkey != localPubkey && member.status == .alreadyInRoom
                    ? .calling : .pending
                members.append(GroupCallInfo(pubkey: member.userPubkey, status: status))
            }
            result[groupID] = members
        }
        return result
    }

    /// Updates the cached presentation of the same call with the Runtime list; the green icon is shown only after this device joins.
    private func applyCurrentGroupPresentation(to result: inout GroupCallInfoData) {
        // Without a current Session or callID, it cannot be confirmed that the list and the cached banner belong to the same call.
        guard let current = context, let callID = current.callID else {
            return
        }

        // The Session list only applies to group calls not yet ended, and must not override the presentation of a DM or an ending call.
        guard current.chatType == .group, current.localPhase != .ending else {
            return
        }

        // Only override banners under the current account created by the same call's business snapshot, to avoid an old Session or media callback recreating a banner.
        guard current.localPubkey == localPubkey,
              result[current.conversationID] != nil,
              stateStore.groupPresentation(groupID: current.conversationID)?.callID == callID else {
            return
        }

        // When no server list has been received yet and the current list is empty, keep the banner's original list.
        // After a server list has been received, an empty list is allowed to clear the banner members.
        guard let members = runtime?.members,
              members.presentationVersion != nil || !members.displayed.isEmpty else {
            return
        }

        // The server may have already marked this device as in the room, but until this device's Stream join completes it should still be shown as waiting.
        let isCurrentGroupJoined = joinedGroupID != nil
        result[current.conversationID] = presentedGroupMembers.map { member in
            let isLocalWaiting = member.pubkey == localPubkey && !isCurrentGroupJoined
            return GroupCallInfo(pubkey: member.pubkey, status: isLocalWaiting ? .pending : member.status)
        }
    }

    /// Notifies the call service to refresh the chat UI when group presentation content changes; deferred to the final result during recovery batch processing.
    func publishGroupPresentationIfChanged() {
        // During the active-calls API batch recovery only update the Store and Runtime, then notify the final result once after completion.
        guard isApplyingRecoverySnapshots == false else {
            return
        }
        guard stateStore.recordPublishedGroupCallData(groupCallData) else {
            return
        }
        delegate?.callSessionControllerDidChangeGroupPresentation(self)
    }
}
