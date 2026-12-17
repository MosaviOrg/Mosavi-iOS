//
//  SearchManager+User.swift
//  MOSS
//

import MossKit

extension SearchManager {
    typealias SearchContactResultCompletion = ([SearchUserModel]) -> Void
    typealias SearchServerModel = SearchUserModel

    /// Search all contact with text
    public func searchContact(
        text: String,
        completion: @escaping SearchContactResultCompletion
    ) {
        queue.async { [weak self] in
            guard let self else { return }
            let result = searchOpr.searchAllContact(text)
            let contactModels = buildContactModels(text: text, searchContacts: result)
            DispatchQueue.asyncMain {
                completion(contactModels)
            }
        }
    }

    /// Search block list contact with text
    public func searchBlockList(
        text: String,
        completion: @escaping SearchContactResultCompletion
    ) {
        queue.async { [weak self] in
            guard let self else { return }
            let result = searchOpr.searchFromBlockedList(text)
            let contactModels = buildContactModels(text: text, searchContacts: result)
            DispatchQueue.asyncMain {
                completion(contactModels)
            }
        }
    }

    func buildContactModels(
        text: String,
        groupId: String? = nil,
        searchContacts: [SearchOperator.SearchUser]
    ) -> [SearchUserModel] {
        var contactModels: [SearchUserModel] = []
        searchContacts.forEach { searchContact in
            let chatID = searchContact.metadata.chatId
            let contactModel = SearchUserModel(searchText: text, chatID: chatID, inGroup: groupId)
            contactModel.updateMetadata(with: searchContact.metadata)
            contactModel.calculateSearchTextRange()
            contactModels.append(contactModel)
        }
        return contactModels
    }

    func buildServerModels(
        text: String,
        searchServers: [SearchOperator.SearchServer]
    ) -> [SearchServerModel] {
        var serverModels: [SearchServerModel] = []
        searchServers.forEach { searchServer in
            let chatID = searchServer.metadata.chatId
            let chatType = searchServer.metadata.chatType
            let serverModel = SearchUserModel(searchText: text, chatID: chatID, chatType: chatType)
            serverModel.updateMetadata(with: searchServer.metadata)
            serverModel.calculateSearchTextRange()
            serverModels.append(serverModel)
        }
        return serverModels
    }
}
