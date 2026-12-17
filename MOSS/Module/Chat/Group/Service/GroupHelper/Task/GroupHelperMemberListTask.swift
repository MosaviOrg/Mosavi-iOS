//
//  GroupHelperMemberListTask.swift
//  MOSS
//

import MossClientDB
import MossNostrKit

/// Paginated request task for the group Member list
final class GroupHelperMemberListTask: GroupHelperTask {
    private let groupList: [GroupChatPaginatedRequestParams.GroupInfo]?

    override init(userKeyPair: KeyPair, requestId: String) {
        self.groupList = nil
        super.init(userKeyPair: userKeyPair, requestId: requestId)
    }

    init(userKeyPair: KeyPair, groupList: [GroupChatPaginatedRequestParams.GroupInfo]) {
        self.groupList = groupList
        super.init(userKeyPair: userKeyPair)
    }

    /// Run paginated requests until all data is fetched
    override func execute() async throws {
        var currentIndex: String?
        var isFirstPage = true

        repeat {
            let response = try await apiService.groupMemberList(requestId: requestId, index: currentIndex, info: isFirstPage ? groupList : nil)

            // Insert current page data into database
            ChatILog("<<GroupHelperMemberListTask>> Fetched \(response.memberList.count) members for requestID: \(requestId), index: \(String(describing: currentIndex))")

            // Handle the response data
            handleResponse(response)

            // Update the index
            currentIndex = response.index
            isFirstPage = false

        } while currentIndex != nil

        finishTask()
    }

    /// List of group ids whose genkey needs updating
    var groupListShouldUpdateGenkey: Set<String> = []
    override func finishTask() {
        // Record in the updateGenkey Task table; the updateGenkey task upgrades them later
        try? TasksOpr.shared.insert(type: .updateGenkey, paramsList: Array(groupListShouldUpdateGenkey))
    }

    private func handleResponse(_ response: GroupChatMemberListResponse) {
        // Process the member list grouped by groupId
        var data: [String: [GroupChatMemberListInfo]] = [:]

        response.memberList.forEach { item in
            let groupId = item.groupId

            // Append if data exists, otherwise create
            var memberList: [GroupChatMemberListInfo] = data[groupId] ?? []
            memberList.append(item)

            // Update data
            data[groupId] = memberList

            /* If there are unhandled members, mark the group as needing a genkey update */
            if item.status == .unhandled {
                groupListShouldUpdateGenkey.insert(groupId)
            }
        }

        // Process member changes group by group
        for (groupId, groupData) in data {
            do {
                let didJoinGroup = try dbCoordinator.applyMemberChangeLogs(
                    groupId: groupId,
                    memberChangeLogs: groupData,
                    isClearOldMembers: false
                )
                // After the DB write completes, the upper layer triggers the join checkpoint once it has the result.
                if didJoinGroup {
                    groupService?.joinGroupCheckPoint(groupId: groupId)
                }
            } catch {
                ChatELog("<<GroupHelperMemberListTask>> Handle member update error for group \(groupId): \(error)")
            }
        }
    }
}
