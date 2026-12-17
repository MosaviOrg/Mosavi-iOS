//
//  CallStateStore.swift
//  MOSS
//

import Foundation

/// Stores account-scoped call snapshots, group presentation state and UI publish records.
@MainActor
final class CallStateStore {
    /// Snapshot save result: updated, old version or duplicate version.
    enum ApplyResult {
        /// The current snapshot version is newer and has been saved.
        case applied
        /// The current snapshot version is lower than the local version and has been ignored.
        case ignoredOldVersion
        /// The current snapshot version equals the local version and has been ignored.
        case ignoredDuplicate
    }

    /// The latest full snapshot saved by callId.
    private var snapshots: [String: CallSnapshot] = [:]
    /// Records the latest version of each call, ignoring old and duplicate events.
    private var localVersions: [String: Int64] = [:]

    /// The valid call snapshot used by the current banner, saved by group ID.
    private(set) var groupPresentations: [String: CallSnapshot] = [:]
    /// The presentation result most recently notified to the chat UI.
    private var publishedGroupCallData: GroupCallInfoData = [:]
}

// MARK: - Business Snapshots

extension CallStateStore {
    /// Applies a full snapshot; saved when received for the first time or when stateVersion is greater than the local version.
    func apply(_ snapshot: CallSnapshot) -> ApplyResult {
        if let localVersion = localVersions[snapshot.callID] {
            if snapshot.stateVersion < localVersion {
                return .ignoredOldVersion
            }
            if snapshot.stateVersion == localVersion {
                return .ignoredDuplicate
            }
        }
        save(snapshot)
        return .applied
    }

    /// Records the version from a successful API response, not allowing the local version to go backwards.
    func recordResponseVersion(callID: String, version: Int64) {
        if let currentVersion = localVersions[callID], version <= currentVersion {
            return
        }
        localVersions[callID] = version
    }

    /// Returns the full snapshot currently saved for the specified call.
    func snapshot(callID: String) -> CallSnapshot? {
        snapshots[callID]
    }

    /// Saves the snapshot and its state version together.
    private func save(_ snapshot: CallSnapshot) {
        snapshots[snapshot.callID] = snapshot
        localVersions[snapshot.callID] = snapshot.stateVersion
    }
}

// MARK: - Group Presentation

extension CallStateStore {
    /// Only accepts a newer valid group list.
    func updateGroupPresentation(_ snapshot: CallSnapshot) -> Bool {
        // Group presentation only accepts the group chat's own full snapshot, to avoid a snapshot of a wrong session or lacking member data overwriting the current presentation.
        // Both active and emptyGrace allow users to keep entering the room, so the corresponding group presentation entry must be kept.
        guard snapshot.chatType == .group,
              snapshot.groupID == snapshot.conversationID,
              snapshot.members != nil,
              snapshot.state == .active || snapshot.state == .emptyGrace else {
            return false
        }
        if let existing = groupPresentations[snapshot.conversationID] {
            // The same call only accepts a higher version, to avoid duplicate or out-of-order old events rolling back the presentation state.
            if existing.callID == snapshot.callID, existing.stateVersion >= snapshot.stateVersion {
                return false
            }
            // When the same group has different calls, keep the snapshot whose room expires later.
            if existing.callID != snapshot.callID, existing.roomExpAt > snapshot.roomExpAt {
                return false
            }
        }
        groupPresentations[snapshot.conversationID] = snapshot
        return true
    }

    /// Deletes the group presentation snapshot corresponding to the specified call.
    func removeGroupPresentation(groupID: String, callID: String) -> Bool {
        guard groupPresentations[groupID]?.callID == callID else {
            return false
        }
        groupPresentations.removeValue(forKey: groupID)
        return true
    }

    /// Returns the presentation snapshot of the specified group.
    func groupPresentation(groupID: String) -> CallSnapshot? {
        groupPresentations[groupID]
    }

    /// Prefers the group presentation snapshot; when missing, returns the latest active call in the business cache.
    func joinableGroupSnapshot(groupID: String) -> CallSnapshot? {
        if let presentation = groupPresentations[groupID] {
            return presentation
        }
        return snapshots.values.lazy.filter {
            $0.chatType == .group && $0.conversationID == groupID &&
                ($0.state == .active || $0.state == .emptyGrace)
        }.max { $0.roomExpAt < $1.roomExpAt }
    }

    /// Returns the group presentation snapshot of the specified call.
    func groupPresentation(callID: String) -> CallSnapshot? {
        groupPresentations.values.first { $0.callID == callID }
    }

    /// Records a new group presentation result; returns false when the content is unchanged.
    func recordPublishedGroupCallData(_ data: GroupCallInfoData) -> Bool {
        guard data != publishedGroupCallData else {
            return false
        }
        publishedGroupCallData = data
        return true
    }
}

// MARK: - Active Calls Reconciliation

extension CallStateStore {
    /// Cleans the recovery cache with the full call set returned by the active-calls API, keeping the version fence.
    /// - Parameter activeCallIDs: IDs of all active calls the server currently allows this account to recover.
    func reconcileActiveCalls(_ activeCallIDs: Set<String>) {
        // Only the content cache is filtered here and localVersions are not deleted, to avoid a late old WS or Push writing back an already cleaned call.
        // Snapshots not returned by the active-calls API are already terminal or the current account has no access, and must not remain as fallback data for active group joins.
        snapshots = snapshots.filter { activeCallIDs.contains($0.key) }

        // The group banner also follows this full set; delete the old callID first so a new call of the same group can be written normally afterwards.
        groupPresentations = groupPresentations.filter { activeCallIDs.contains($0.value.callID) }
    }
}
