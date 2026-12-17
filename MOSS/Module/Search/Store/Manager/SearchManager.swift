//
//  SearchManager.swift
//  MOSS
//

import Foundation
import MossNostrKit
import MossKit

/// Search interface,
/// Result will tansform db model to ``SearchBaseModel``
class SearchManager {
    let queue = DispatchQueue(label: "com.moss.searchManager", qos: .default)
    let searchOpr = SearchOperator()

    /// Local results of global search.
    ///
    /// Only includes data the local DB can return synchronously; remote unjoined channel search is requested separately to avoid a single completion being called multiple times.
    struct SearchAllLocalResult {
        let contacts: [SearchUserModel]
        let groups: [SearchGroupModel]
        let channels: [SearchChannelModel]
        let chatMsgs: [SearchBaseModel]
    }

    /// Local search results used when forwarding / selecting a chat target.
    struct SearchJoiningChatTargetsResult {
        let contacts: [SearchUserModel]
        let groups: [SearchGroupModel]
        let channels: [SearchChannelModel]
    }

    /// Searches global local data.
    ///
    /// Only queries contacts, groups, joined channels, chat messages and team accounts in the local DB;
    /// does not include remote unjoined channel search. Runs on `queue` internally and calls back once on the main thread.
    public func searchLocalAll(
        text: String,
        completion: @escaping (SearchAllLocalResult) -> Void
    ) {
        queue.async { [weak self] in
            guard let self else { return }
            let result = searchOpr.searchAll(text)
            let contactModels = buildContactModels(text: text, searchContacts: result.searchContacts)
            let groupModels = buildGroupModels(text: text, searchContacts: result.searchGroups)
            let channelModels = buildChannelModels(text: text, searchChannels: result.searchChannels)
            let chatMsgModels = buildChatMsgModels(text: text, searchChats: result.searchChats)
            let serverModels = buildServerModels(text: text, searchServers: result.searchServers)
            // Team accounts and contacts are merged for display for now.
            let contactAndServerModels = contactModels + serverModels
            DispatchQueue.asyncMain {
                completion(
                    SearchAllLocalResult(
                        contacts: contactAndServerModels,
                        groups: groupModels,
                        channels: channelModels,
                        chatMsgs: chatMsgModels
                    )
                )
            }
        }
    }

    /// Searches local contacts, joined groups and joined channels.
    public func searchLocalJoiningChatTargets(
        text: String,
        completion: @escaping (SearchJoiningChatTargetsResult) -> Void
    ) {
        queue.async { [weak self] in
            guard let self else { return }
            let contactResult = searchOpr.searchAllContact(text)
            let groupResult = searchOpr.searchGroupJoining(text)
            let channelResult = searchOpr.searchChannelJoining(text)
            let contactModels = buildContactModels(text: text, searchContacts: contactResult)
            let groupModels = buildGroupModels(text: text, searchContacts: groupResult)
            let channelModels = buildChannelModels(text: text, searchChannels: channelResult)
            DispatchQueue.asyncMain {
                completion(
                    SearchJoiningChatTargetsResult(
                        contacts: contactModels,
                        groups: groupModels,
                        channels: channelModels
                    )
                )
            }
        }
    }
}
