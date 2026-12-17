//
//  RepairDMChatHistoryTask.swift
//  MOSS
//

import Foundation
import MossClientDB
import MossNostrKit

/// Repairs the data inconsistency where a contact has been restored but the corresponding DM Chat record is missing.
///
/// Contacts are restored from 39301 events, and Chats were originally restored from 39302 events. When the server no longer provides some historical 39302 events,
/// a ContactEntity may exist locally without the ChatEntity that the message page and chat list depend on. This task is always scheduled after
/// ChatExtAttrSentHistoryEventTask; HistoryEventTaskManager guarantees that the historical 39302 handler
/// has finished writing to the database, then truly missing records are filled in, so Chat state that was restored normally is not overwritten.
class RepairDMChatHistoryTask: HistoryEventTaskProtocol {
    /// Runs the consistency check on every login, so a one-time local insert failure does not skip the repair forever.
    static var alreadyFetched: Bool = false

    /// This task only repairs the current user's database and does not need the account key.
    required init(keyPair: KeyPair) {}

    /// Scans contacts and fills in missing default DM records.
    ///
    /// The HistoryTask environment has no WebSocket connection, so the repair only writes to the local database and does not resend 39302.
    /// Other devices cannot get this repair through Relay; each runs the same local fill-in check on its own login.
    /// A failed insert of a single record does not interrupt login, and later logins will try to fill it in again.
    func runTask() async -> HistoryEventTaskResult {
        repairMissingDMChats()
        return .fetchSucceed(nil)
    }

    /// When the sign-up flow skips the task, no completion state needs to be recorded, so later logins still run the check.
    func finish() {}

    /// Batch-queries existing Chats and inserts default DM Chats for contacts that have none at all.
    private func repairMissingDMChats() {
        // chatIdList returns all primary keys in the Contact table, unaffected by the blocklist filtering of the contact list.
        // Even if a contact is currently blocked, its Chat data is kept, so it need not be rebuilt when they are unblocked.
        let contactIDs = ContactOpr.shared.chatIdList()
        guard !contactIDs.isEmpty else {
            return
        }

        // Build the set of existing IDs with a single raw Chat query, avoiding a database access per contact.
        // existingIds must not be used because that API excludes records with chatting=false; such Chats still exist,
        // and their states such as hidden, muted, pinned and left-chat must be preserved rather than rewritten with defaults.
        let existingChatIDs = Set(
            ChatOpr.shared.findWithoutMetadata(ids: contactIDs).map(\.id)
        )
        let missingChatIDs = contactIDs.filter { !existingChatIDs.contains($0) }
        guard !missingChatIDs.isEmpty else {
            return
        }

        // When historical 39302 events can no longer be restored, the old pinned, muted, hidden states, message cleanup boundary and read time cannot be restored either.
        // Records in the same repair share the task execution time as the Chat creation time, rather than faking the lost 39302 time.
        let createdAt = Int64(Date().currentTimestamp)
        // The fill-in is a silent data repair during login; inserts send no notifications, to avoid refreshing the chat list one by one.
        for chatID in missingChatIDs {
            // Rebuilt history contact conversations are hidden by default, so not all history contacts appear directly in the Chat list.
            var defaultAttr = ChatExtAttr(
                isHide: true,
                type: ChatType.dm.rawValue
            )
            // type 103 is the startChat message after becoming friends; its time plus 1 serves as the local read boundary.
            // If it is not found, nothing is assigned to ChatExtAttr, and lastReadedAt keeps the database default of 0 after insertion.
            if let lastReadedAt = latestStartChatReadTime(chatID: chatID) {
                defaultAttr.lastReadedAt = lastReadedAt
            }

            // When a single insert fails, continue with the other contacts, so one bad local record does not interrupt the whole login flow.
            // The task does not persist a completion state, so records that failed this time go through the fill-in check again on later logins.
            try? ChatOpr.shared.insert(
                id: chatID,
                attr: defaultAttr,
                createdAt: createdAt,
                isNotify: false
            )
        }
    }

    /// Queries the latest startChat message in the given DM and computes the read boundary for the rebuilt Chat.
    ///
    /// The special messages returned by `listSpecialWith` are sorted by creation time descending, so the first `.startChat`
    /// is the contact's latest type 103 message. The query uses no paging limit, so 103 is not missed when there are many other special messages.
    /// - Parameter chatID: The contact's pubkey, which is also the DM Chat ID.
    /// - Returns: The latest startChat message time plus 1; nil if none exists.
    private func latestStartChatReadTime(chatID: String) -> Int64? {
        // Read all special messages of this Chat at once, so the latest startChat is not truncated by the default count limit.
        let specialMessages = MessageOpr.shared.listSpecialWith(
            chatId: chatID,
            limit: Int.max,
            until: Int64.max
        )
        // Identify startChat with MessageEntity's public semantic properties, so the task does not depend on underlying database fields.
        guard let startChatMessage = specialMessages.first(where: {
            $0.type == .startChat
        }) else {
            return nil
        }
        return startChatMessage.createdAt + 1
    }
}
