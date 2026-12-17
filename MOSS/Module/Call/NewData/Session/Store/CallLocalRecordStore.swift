//
//  CallLocalRecordStore.swift
//  MOSS
//

import Foundation
import MossClientDB
import MossKit
import MossNostrKit

/// Manages gray call records visible only to the current account.
@MainActor
enum CallLocalRecordStore {
    /// Provides the message table operation instance in one place, to avoid business flows accessing the singleton directly.
    private static var messageOpr: MessageOpr {
        MessageOpr.shared
    }

    /// Writes a gray system message for a group call busy event; the same call is recorded only once.
    /// - Parameters:
    ///   - payload: Call prompt data sent by the call prompt event.
    ///   - occurredAt: Server transaction time in the event envelope, in milliseconds.
    static func recordNotJoinedIfNeeded(_ payload: CallToastPayload, occurredAt: Int64) {
        guard CallToastCode(rawValue: payload.code) == .groupInviteBusy else {
            return
        }
        guard let groupID = payload.params.groupId,
              let inviterPubkey = payload.params.inviterPubkey else {
            CallELog("CallLocalRecordStore missing groupId or inviterPubkey, callID: \(payload.callID)")
            return
        }
        insertLocalGroupCallRecord(
            recordID: payload.callID,
            groupID: groupID,
            callerPubkey: inviterPubkey,
            callState: ChatCallState.busy.rawValue,
            // The message table uses second-level time; add one second so the local not-joined record sorts after the corresponding server event.
            createdAt: occurredAt / 1_000 + 1
        )
    }

    /// Records the gray notification that a DM call could not be initiated because the peer's version is too low.
    /// - Parameters:
    ///   - peerPubkey: Peer public key, also the DM conversation ID.
    ///   - callerPubkey: Public key of the current initiator, as the author of the local notification message.
    ///   - isVideo: Whether it is a video call, used to choose the localized text written to the database.
    static func recordDMVersionIncompatible(
        peerPubkey: String,
        callerPubkey: String,
        isVideo: Bool
    ) {
        let textKey = isVideo
            ? "call_version_incompatible_video_gray_text"
            : "call_version_incompatible_voice_gray_text"
        insertPlaintextNotification(
            conversationID: peerPubkey,
            text: textKey.localized,
            author: callerPubkey,
            kind: .directMessage
        )
    }

    /// Records that the create-call API could not initiate the group call because all members' versions are too low.
    /// - Parameters:
    ///   - groupID: The group conversation ID the local message belongs to.
    ///   - callerPubkey: Public key of the current initiator, as the author of the local notification message.
    static func recordAllVersionIncompatible(
        groupID: String,
        callerPubkey: String
    ) {
        insertPlaintextNotification(
            conversationID: groupID,
            text: "call_group_version_incompatible_initiator_gray_text".localized,
            author: callerPubkey,
            kind: .groupMessage
        )
    }

    /// Wraps the already localized body as a plaintext notification, and writes it through the message database's public entry point.
    /// - Parameters:
    ///   - conversationID: The DM or group conversation ID the local notification belongs to.
    ///   - text: Display text already resolved by the current language at insertion time.
    ///   - author: Public key of the current caller, to keep the local message from counting toward unread.
    ///   - kind: DM uses directMessage, group chat uses groupMessage.
    private static func insertPlaintextNotification(
        conversationID: String,
        text: String,
        author: String,
        kind: EventKind
    ) {
        let notification = NotificationMessage.plaintext(
            info: NotificationMessage.PlaintextInfo(text: text)
        )
        guard let plaintext = notification.toJsonString() else {
            CallELog("CallLocalRecordStore failed to encode plaintext notification, chatID: \(conversationID)")
            return
        }

        try? messageOpr.insert(
            chatId: conversationID,
            plaintext: plaintext,
            author: author,
            recipient: conversationID,
            // A create-call failure response has no occurredAt; use the current second plus 1 as the local record time.
            createdAt: Int64(Date().currentTimestamp) + 1,
            kind: kind,
            type: .notification,
            isUpdateChat: true,
            isNotify: true
        )
    }

    /// Writes a gray group call record stored only on this device, and refreshes the corresponding conversation.
    /// - Parameters:
    ///   - recordID: Local message ID, also used to guard against the same result being processed repeatedly.
    ///   - groupID: The group conversation ID the local message belongs to.
    ///   - callerPubkey: Public key of the message sender and the call caller.
    ///   - callState: Raw value of the state used to distinguish the business semantics of the gray record.
    ///   - createdAt: Second-level message timestamp.
    private static func insertLocalGroupCallRecord(
        recordID: String,
        groupID: String,
        callerPubkey: String,
        callState: String,
        createdAt: Int64
    ) {
        // The call ID is a stable idempotency key; when a record or deletion marker already exists, do not write again.
        guard messageOpr.find(id: recordID) == nil else {
            return
        }

        let tagExtra = EventTagExtra(
            chatCallState: callState,
            chatCallType: ChatCallType.group.rawValue,
            caller: callerPubkey
        )
        guard let tagExtraString = tagExtra.toJsonString() else {
            CallELog("CallLocalRecordStore failed to encode tag extra, recordID: \(recordID)")
            return
        }

        let content = ChatCallType.group.description
        let entity = MessageEntity(
            id: recordID,
            pubkey: callerPubkey,
            kind: .groupVoiceCallMsg,
            content: content,
            tags: [
                Tag.id(groupID),
                Tag.messageType(MessageType.groupCall.rawValue),
                Tag.extra(tagExtraString)
            ],
            createdAt: createdAt,
            plaintext: content,
            chatId: groupID,
            type: MessageType.groupCall.rawValue,
            state: .success
        )

        do {
            try messageOpr.replace(with: entity)
            // Refresh the conversation's visible state first, then notify the opened chat page to insert the gray system message.
            ChatOpr.shared.showChat(id: groupID, type: .group, isNotify: true)
            NotificationCenter.default.post(name: .NewMessageDidReceived, object: entity)
        } catch {
            // A local record failure must not block the dialog or Toast display of the same call flow.
            CallELog("CallLocalRecordStore failed to insert record, recordID: \(recordID), error: \(error)")
        }
    }

    /// Deletes the corresponding not-joined record after successfully joining the specified group call.
    /// - Parameters:
    ///   - callID: ID of the call instance successfully joined, also the local message ID.
    ///   - groupID: Group ID the call belongs to, used to scope the record and refresh the conversation.
    static func removeNotJoined(callID: String, groupID: String) {
        guard let entity = messageOpr.find(id: callID),
              entity.deletedAt == 0,
              entity.chatId == groupID,
              entity.type == .groupCall,
              entity.tagExtra?.chatCallState == ChatCallState.busy.rawValue else {
            return
        }
        // A logical delete keeps a marker with the same ID, to avoid a late or duplicate call prompt event regenerating the not-joined record.
        messageOpr.delete(ids: [callID], chatId: groupID, isNotify: true)
    }
}
