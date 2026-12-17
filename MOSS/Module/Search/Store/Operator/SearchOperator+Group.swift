//
//  SearchOperator+Group.swift
//  MOSS
//

import MossClientDB
import MossNostrKit

extension SearchOperator {

    private var groupMemberFTSOpr: GroupMemberFTSOpr {
        return GroupMemberFTSOpr.shared
    }

    private var groupNameFTSOpr: GroupNameFTSOpr {
        return GroupNameFTSOpr.shared
    }

    // MARK: - search group user

    func searchGroupMember(_ keyword: String) -> [SearchGroup] {
        // Find matching group members
        let data = try? groupMemberFTSOpr.search(keyword: keyword)

        guard let data else {
            return []
        }

        var dataMap: [String: SearchUser] = [:]
        data.forEach { pair in
            let metadata = pair.userMetadata
            let member = pair.member
            let searchMember = SearchUser(metadata: metadata, user: member)
            dataMap[member.id] = searchMember
        }
        let groupIds = dataMap.keys
        let groups = GroupMetadataOpr.shared.find(ids: Array(groupIds))

        var result: [SearchGroup] = []
        groups.forEach { group in
            let searchMember = dataMap[group.id]
            let searchGroup = SearchGroup(metadata: group, searchMember: searchMember)
            result.append(searchGroup)
        }
        return result
    }

    /// Searches members of the given group
    func searchUserFromGroup(id: String, keyword: String) throws -> [SearchUser] {
        // keywork may be pubkey
        if let pubkey = try? NostrUtils.parseToPubkey(keyword),
           let result = try? groupMemberFTSOpr.findMember(groupId: id, pubkeys: [pubkey]).first {
            let searchUser = SearchUser(metadata: result.userMetadata, user: result.member)
            return [searchUser]
        }

        let data = try groupMemberFTSOpr.search(groupId: id, keyword: keyword)
        var result: [SearchUser] = []
        data.forEach { pair in
            let metadata = pair.userMetadata
            let member = pair.member
            let searchMember = SearchUser(metadata: metadata, user: member)
            result.append(searchMember)
        }
        return result
    }

    // MARK: - search group

    /// Searches group names and aliases
    func searchAllGroup(_ keyword: String) -> [SearchGroup] {
        var groups: [SearchGroup] = []
        if let data = try? groupNameFTSOpr.search(keyword: keyword) {
            data.forEach { metadata in
                let searchGroup = SearchGroup(metadata: metadata, searchMember: nil)
                groups.append(searchGroup)
            }
        }

        let groupMembers = searchGroupMember(keyword)

        // Merge groups and groupMembers
        var groupMap: [String: SearchGroup] = [:]
        groupMembers.forEach { group in
            groupMap[group.metadata.chatId] = group
        }

        groups.forEach { group in
            groupMap[group.metadata.chatId] = group
        }
        let groupResult = Array(groupMap.values)

        return groupResult
    }

    /// Searches groups saved in the address book
    func searchGroupInContact(_ keyword: String) -> [SearchGroup] {
        var result: [SearchGroup] = []
        if let data = try? groupNameFTSOpr.search(keyword: keyword) {
            data.forEach { metadata in
                if metadata.saveToContacts == true {
                    let searchGroup = SearchGroup(metadata: metadata, searchMember: nil)
                    result.append(searchGroup)
                }
            }
        }
        return result
    }

    /// Searches groups the current user is joining
    func searchGroupJoining(_ keyword: String) -> [SearchGroup] {
        var result: [SearchGroup] = []
        if let data = try? groupNameFTSOpr.search(keyword: keyword) {
            data.forEach { metadata in
                if GroupMemberOpr.shared.findSelf(groupId: metadata.id) != nil {
                    let searchGroup = SearchGroup(metadata: metadata, searchMember: nil)
                    result.append(searchGroup)
                }
            }
        }
        return result
    }

    /// Searches the current user's group list
    /// - Parameters:
    /// - keyword: Search keyword
    /// - inContact: Whether the group is in the address book
    /// - joining: Whether it is a group being joined
    func searchGroupList(_ keyword: String, inContact: Bool = false, joining: Bool = false) -> [SearchGroup] {
        var result: [SearchGroup] = []
        guard let data = try? groupNameFTSOpr.search(keyword: keyword) else {
            return result
        }
        result = data.compactMap({ metadata in
            if inContact && metadata.saveToContacts != true {
                return nil
            }
            if joining && GroupMemberOpr.shared.findSelf(groupId: metadata.id) == nil {
                return nil
            }
            return SearchGroup(metadata: metadata, searchMember: nil)
        })
        return result
    }
}
