//
//  GroupHelperMetadataListTask.swift
//  MOSS
//

import MossNostrKit

/// Paginated request task for the group Metadata list
final class GroupHelperMetadataListTask: GroupHelperTask {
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
            let response = try await apiService.groupMetadataList(requestId: requestId, index: currentIndex, info: isFirstPage ? groupList : nil)

            // Insert the current page data into the database
            let metadataList = response.metadataList
            ChatILog("<<GroupHelperMetadataListTask>> Fetched \(metadataList.count) metadata for requestID: \(requestId), index: \(String(describing: currentIndex))")

            metadataList.forEach { item in
                do {
                    try dbCoordinator.handleMetadataUpdated(
                        groupId: item.groupId,
                        versionNumber: item.versionNumber,
                        owner: item.owner,
                        metadata: item.metadata
                    )
                    try dbCoordinator.handleRolesReset(
                        groupId: item.groupId,
                        versionNumber: item.versionNumber,
                        owner: item.owner,
                        adminList: item.adminList
                    )
                } catch {
                    ChatELog("<<GroupHelperMetadataListTask>> handleMetadataUpdated with group: \(item.groupId) has error: \(error.localizedDescription)")
                }
            }

            // Update the index
            currentIndex = response.index
            isFirstPage = false

        } while currentIndex != nil
    }
}
