//
//  SearchOperator+Types.swift
//  MOSS
//

import MossClientDB

extension SearchOperator {

    // MARK: - Aggregate Search

    /// Aggregated global local search result, including contacts, groups, joined channels, chat history and team accounts
    struct SearchAllResult {
        let searchContacts: [SearchUser]
        let searchGroups: [SearchGroup]
        let searchChannels: [SearchChannel]
        let searchChats: [SearchChat]
        let searchServers: [SearchServer]
    }

    /// Data structure for searching contacts, blocklist, group members, channel members, etc.
    struct SearchUser {
        let metadata: SearchMetadataProtocol
        let user: SearchUserProtocol
    }

    /// Data structure for searching group chats
    struct SearchGroup {
        let metadata: SearchMetadataProtocol
        /// The search result has members in the group
        let searchMember: SearchUser?
    }

    /// Data structure for searching channels
    struct SearchChannel {
        let metadata: ChannelMetadataEntity
    }

    /// Data structure for searching chat history
    struct SearchChat {
        let metadata: SearchMetadataProtocol?
        let msgCount: Int
        let latestMsg: MessageEntity
    }

    /// Data structure for searching team accounts
    struct SearchServer {
        let metadata: SearchMetadataProtocol
        let server: SearchUserProtocol
    }

    // MARK: - Chat Message Search

    /// Message search result within a given conversation, including conversation info and the list of matched messages
    struct SearchChatMessageResult {
        let chatEntity: ChatEntity
        let searchMsgs: [SearchChatMessage]
    }

    /// A single matched message within a given conversation and its sender info
    struct SearchChatMessage {
        let metadata: UserMetadataEntity?
        let msgEntity: MessageEntity
    }
}
