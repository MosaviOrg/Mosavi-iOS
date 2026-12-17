//
//  SearchManager+Group.swift
//  MOSS
//

import MossKit

extension SearchManager {
    typealias SearchGroupResultCompletion = ([SearchGroupModel]) -> Void
    typealias SearchGroupMemberResultCompletion = ([SearchUserModel]) -> Void

    /// Search all group
    public func searchGroup(
        text: String,
        completion: @escaping SearchGroupResultCompletion
    ) {
        queue.async { [weak self] in
            guard let self else { return }
            let result = searchOpr.searchAllGroup(text)
            let contactModels = buildGroupModels(text: text, searchContacts: result)
            DispatchQueue.asyncMain {
                completion(contactModels)
            }
        }
    }

    /// Search group within save to my contact
    public func searchGroupInContacts(
        text: String,
        completion: @escaping SearchGroupResultCompletion
    ) {
        queue.async { [weak self] in
            guard let self else { return }
            let result = searchOpr.searchGroupInContact(text)
            let contactModels = buildGroupModels(text: text, searchContacts: result)
            DispatchQueue.asyncMain {
                completion(contactModels)
            }
        }
    }

    /// Search group which current user joining
    public func searchJoiningGroup(
        text: String,
        completion: @escaping SearchGroupResultCompletion
    ) {
        queue.async { [weak self] in
            guard let self else { return }
            let result = searchOpr.searchGroupJoining(text)
            let contactModels = buildGroupModels(text: text, searchContacts: result)
            DispatchQueue.asyncMain {
                completion(contactModels)
            }
        }
    }

    /// Search group which current user joining and saved to my contact
    public func searchJoiningGroupsInContacts(
        text: String,
        completion: @escaping SearchGroupResultCompletion
    ) {
        queue.async { [weak self] in
            guard let self else { return }
            let result = searchOpr.searchGroupList(text, inContact: true, joining: true)
            let groupModels = buildGroupModels(text: text, searchContacts: result)
            DispatchQueue.asyncMain {
                completion(groupModels)
            }
        }
    }

    /// Search member in group
    public func searchGroupMember(
        groupId: String,
        text: String,
        completion: @escaping SearchGroupMemberResultCompletion
    ) {
        queue.async { [weak self] in
            guard let self else { return }
            let result = try? searchOpr.searchUserFromGroup(id: groupId, keyword: text)
            let contactModels = buildContactModels(text: text, groupId: groupId, searchContacts: result ?? [])
            DispatchQueue.asyncMain {
                completion(contactModels)
            }
        }
    }

    func buildGroupModels(
        text: String,
        searchContacts: [SearchOperator.SearchGroup]
    ) -> [SearchGroupModel] {
        var contactModels: [SearchGroupModel] = []
        searchContacts.forEach { searchContact in
            let chatID = searchContact.metadata.chatId
            let groupModel = SearchGroupModel(searchText: text, chatID: chatID, chatType: .group)
            groupModel.updateMetadata(with: searchContact.metadata)
            groupModel.updateSearchMember(metadata: searchContact.searchMember?.metadata,
                                          user: searchContact.searchMember?.user)
            groupModel.calculateSearchTextRange()
            contactModels.append(groupModel)
        }
        return contactModels
    }
}
