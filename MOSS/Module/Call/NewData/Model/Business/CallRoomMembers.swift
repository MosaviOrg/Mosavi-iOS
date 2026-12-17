//
//  CallRoomMembers.swift
//  MOSS
//

import Foundation

/// Stores the display list and the members in the current Stream call separately.
struct CallRoomMembers {
    /// Stores remote in-room members keyed by Stream sessionId.
    private(set) var participants: [String: StreamCallParticipant] = [:]
    /// The current ordered display list; may include members who are being called or joining.
    private(set) var displayed: [CallActiveMember] = []
    /// Records the display list version separately.
    private(set) var presentationVersion: Int64?

    /// Replaces the display list; an empty array means clear it; in-room members are not modified.
    @discardableResult
    mutating func apply(_ members: [CallActiveMember], version: Int64) -> Bool {
        if let current = presentationVersion, version <= current {
            return false
        }
        var seen: Set<String> = []
        displayed = members.filter { seen.insert($0.userPubkey).inserted }
        presentationVersion = version
        return true
    }

    /// Sets the initial waiting list without overwriting an existing list.
    mutating func seed(_ members: [CallActiveMember]) {
        guard presentationVersion == nil, displayed.isEmpty else {
            return
        }
        displayed = members
    }

    /// Records a member joining the room; a repeated notification only updates audio/video info.
    mutating func join(_ participant: StreamCallParticipant) {
        let isNew = participants.updateValue(participant, forKey: participant.sessionID) == nil
        if isNew {
            markJoined(participant.userPubkey)
        }
    }

    /// Shows the member as joined, appending if not in the list.
    mutating func markJoined(_ pubkey: String) {
        let member = CallActiveMember(userPubkey: pubkey, status: .alreadyInRoom)
        if let index = displayed.firstIndex(where: { $0.userPubkey == pubkey }) {
            displayed[index] = member
        } else {
            displayed.append(member)
        }
    }

    /// Only updates members still in the room, ignoring callbacks after they leave.
    @discardableResult
    mutating func update(_ participant: StreamCallParticipant) -> Bool {
        guard participants[participant.sessionID] != nil else {
            return false
        }
        participants[participant.sessionID] = participant
        return true
    }

    /// Removes the leave record; the user is removed from the display list only after all of their sessions have left.
    @discardableResult
    mutating func remove(_ participant: StreamCallParticipant, localPubkey: String, localJoined: Bool) -> Bool {
        guard let removed = participants.removeValue(forKey: participant.sessionID) else {
            return false
        }
        let hasInstance = participants.values.contains { $0.userPubkey == removed.userPubkey }
        let isLocal = localJoined && removed.userPubkey == localPubkey
        if !hasInstance && !isLocal {
            displayed.removeAll { $0.userPubkey == removed.userPubkey }
        }
        return true
    }

    /// Takes other in-room users from the Stream members, deduplicated by pubkey.
    func remotePubkeys(excluding localPubkey: String) -> Set<String> {
        Set(participants.values.map(\.userPubkey)).subtracting([localPubkey])
    }

    /// Takes other pending-join users from the display list, excluding users already in the room.
    func pendingPubkeys(excluding localPubkey: String) -> Set<String> {
        let pending = displayed.filter { $0.status == .alreadyRinging || $0.status == .joining }.map(\.userPubkey)
        return Set(pending).subtracting(remotePubkeys(excluding: localPubkey)).subtracting([localPubkey])
    }

    /// Checks whether there are no other in-room or pending-join users left.
    func hasNoOtherMembers(localPubkey: String) -> Bool {
        remotePubkeys(excluding: localPubkey).isEmpty && pendingPubkeys(excluding: localPubkey).isEmpty
    }
}
