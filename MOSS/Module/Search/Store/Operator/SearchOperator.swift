//
//  SearchOperator.swift
//  MOSS
//

import MossClientDB
import Foundation
import MossNostrKit

/// DB Search operator
class SearchOperator {
    private var messageFTSOpr: MessageFTSOpr {
        return MessageFTSOpr.shared
    }
    var userNameFTSOpr: UserNameFTSOpr {
        return UserNameFTSOpr.shared
    }
    private var serverNameFTSOpr: ServerNameFTSOpr {
        return ServerNameFTSOpr.shared
    }

    /// Global search of local data: contacts, groups, joined channels, chat history and team accounts
    public func searchAll(_ keyword: String, limit: Int = 20) -> SearchAllResult {
        let defaultOffset = 0

        let chats = searchAllMsg(keyword, limit: limit, offset: defaultOffset)
        let contacts = searchAllContact(keyword)
        let groups = searchAllGroup(keyword)
        let channels = searchChannelJoining(keyword)
        let servers = searchServer(keyword)

        return SearchAllResult(
            searchContacts: contacts,
            searchGroups: groups,
            searchChannels: channels,
            searchChats: chats,
            searchServers: servers
        )
    }

    // MARK: - search chat message

    /// Searches messages of the given chat
    /// - Returns: Array of msg entity and msg user metadata
    public func searchInChat(
        chatId: String,
        keyword: String,
        limit: Int = 20,
        offset: Int = 0
    ) -> SearchChatMessageResult? {
        guard let chatEntity = ChatOpr.shared.find(id: chatId) else {
            return nil
        }
        var searchMsgs: [SearchChatMessage] = []
        let msgs = try? messageFTSOpr.searchInChat(keyword: keyword, chatId: chatId, limit: limit, offset: offset)

        guard let msgs, msgs.count > 0 else {
            return SearchChatMessageResult(chatEntity: chatEntity, searchMsgs: searchMsgs)
        }

        // Get the pubkeys of all messages and query their metadata
        var pubkeySet: Set<String> = []
        msgs.forEach { msgEntity in
            pubkeySet.insert(msgEntity.pubkey)
        }
        let allMetadata = UserMetadataOpr.shared.find(pubkeys: Array(pubkeySet))
        var metadataMap: [String: UserMetadataEntity] = [:]
        allMetadata.forEach { metadata in
            metadataMap[metadata.pubkey] = metadata
        }

        msgs.forEach { msgEntity in
            let metadata = metadataMap[msgEntity.pubkey]
            let chatMsg = SearchChatMessage(metadata: metadata, msgEntity: msgEntity)
            searchMsgs.append(chatMsg)
        }
        return SearchChatMessageResult(chatEntity: chatEntity, searchMsgs: searchMsgs)
    }

    /// Searches messages of all chats and groups the statistics
    /// Used by the home search bar; no chat or message type is specified
    public func searchAllMsg(_ keyword: String, limit: Int = 20, offset: Int = 0) -> [SearchChat] {
        let data = try? messageFTSOpr.searchGroupByChat(keyword: keyword, limit: limit, offset: offset)
        var result: [SearchChat] = []
        data?.forEach({ pair in
            let chatId = pair.msg.chatId
            switch pair.msg.chatType {
            case .dm:
                let userEntity = UserMetadataOpr.shared.find(pubkey: chatId)
                let searchChat = SearchChat(metadata: userEntity, msgCount: pair.count, latestMsg: pair.msg)
                result.append(searchChat)
            case .group:
                let groupEntity = GroupMetadataOpr.shared.find(id: chatId)
                let searchChat = SearchChat(metadata: groupEntity, msgCount: pair.count, latestMsg: pair.msg)
                result.append(searchChat)
            case .channel:
                let channelEntity = ChannelMetadataOpr.shared.find(id: chatId)
                let searchChat = SearchChat(metadata: channelEntity, msgCount: pair.count, latestMsg: pair.msg)
                result.append(searchChat)
            case .team:
                break
            }
        })
        return result
    }

    // MARK: - search server metadatateam

    func searchServer(_ keyword: String) -> [SearchServer] {
        let lang = SettingsServiceInstance.appLanguage
        let data = try? serverNameFTSOpr.search(keyword: keyword, lang: lang)
        guard let data else {
            return []
        }

        var result: [SearchServer] = []
        data.forEach { metadata in
            // Currently only team accounts
            if metadata.type == .team {
                if let contact = ServerMetadataOpr.shared.findTeamAsContact(lang: lang) {
                    let searchServer = SearchServer(metadata: metadata, server: contact)
                    result.append(searchServer)
                }
            }
        }
        return result
    }
}
