//
//  GroupHelperTaskManager.swift
//  MOSS
//

import MossClientDB
import MossNostrKit

class GroupHelperTaskManager {
    let userKeyPair: KeyPair
    var requestId: String?

    init(userKeyPair: KeyPair) {
        self.userKeyPair = userKeyPair
    }

    func syncGroupData() async {
        let requestId = UUID().uuidString
        do {
            let genkeyTask = GroupHelperGenkeyListTask(userKeyPair: userKeyPair, requestId: requestId, groupList: groupInfoList())
            try await genkeyTask.execute()

            let metadataTask = GroupHelperMetadataListTask(userKeyPair: userKeyPair, requestId: requestId)
            try? await metadataTask.execute()

            let memberTask = GroupHelperMemberListTask(userKeyPair: userKeyPair, requestId: requestId)
            try? await memberTask.execute()
            /* Update genkey */
            let updateGenkeyTask = GroupHelperUpdateGenkeyTask(userKeyPair: userKeyPair)
            await updateGenkeyTask.execute()
        } catch {
            ChatELog("<<GroupHelperTaskManager>> Sync group data request: \(requestId) failed: \(error.localizedDescription)")
        }
    }

    private func groupInfoList() -> [GroupChatPaginatedRequestParams.GroupInfo] {
        let genkeyList = GroupKeyOpr.shared.findAllNewestGenkeys()
        // metadataVer dictionary
        let metadataVerDict = GroupMetadataOpr.shared.findVer()
        // memberVer dictionary
        let memberVerDict = GroupMemberOpr.shared.findVer()

        let groupList = genkeyList.map {
            GroupChatPaginatedRequestParams.GroupInfo(
                groupId: $0.id,
                versionNumber: .init(
                    memberVer: memberVerDict[$0.id] ?? 0,
                    genkeyVer: $0.ver,
                    metadataVer: metadataVerDict[$0.id] ?? 0
                )
            )
        }
        return groupList
    }
}
