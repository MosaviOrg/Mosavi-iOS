//
//  GroupHelperUpdateGenkeyTask.swift
//  MOSS
//

import MossClientNet

import MossClientDB
import MossNostrKit

/// Task that updates the group genkey when unhandled data is found after fetching members by page
final class GroupHelperUpdateGenkeyTask: GroupHelperTask {
    private var tasksIds: [Int] = []
    private var groupList: [String] = []

    override func execute() async {
        prepareTask()
        if groupList.isEmpty {
            ChatILog("<<GroupHelperUpdateGenkeyTask>> \(requestId) No groups to update genkey.")
            return
        }
        ChatILog("<<GroupHelperUpdateGenkeyTask>> \(requestId) Start to update genkey for groups count: \(groupList.count)")
        for groupId in groupList {
            do {
                try await updateGenkey(for: groupId)
            } catch {
                // Retryable errors such as network loss or timeout are recorded in the Task table and retried later
                switch error {
                case ApiServiceError.timedout, ApiServiceError.notConnected:
                    // Failures are recorded in the Task table and retried later
                    try? TasksOpr.shared.insert(type: .updateGenkey, params: groupId)
                default:
                    break
                }
                ChatELog("<<GroupHelperUpdateGenkeyTask>> \(requestId) Failed to update genkey for group \(groupId): \(error)")
            }
        }
        ChatILog("<<GroupHelperUpdateGenkeyTask>> \(requestId) Finished updating genkey for groups count: \(groupList.count)")
        finishTask()
    }

    override func prepareTask() {
        let tasks = TasksOpr.shared.list(type: .updateGenkey)
        if tasks.isEmpty {
            return
        }

        let tasksIds = tasks.map { $0.id }
        let groupList = Set(tasks.map { $0.params })
        self.tasksIds = tasksIds
        self.groupList = Array(groupList)
    }

    override func finishTask() {
        // Delete the task ids of this run
        if tasksIds.isEmpty {
            return
        }
        try? TasksOpr.shared.delete(ids: tasksIds)
    }

    private func updateGenkey(for id: String) async throws {
        guard let groupService else {
            throw GroupServiceError.serviceNotAvailable
        }
        let mySelf = GroupMemberOpr.shared.findSelf(groupId: id)
        // Only the owner and admins have permission to update the genkey
        guard mySelf?.role == .owner || mySelf?.role == .admin else {
            return
        }

        let startTime = Date()

        let groupVersionNumber = GroupHelper.groupVersionNumber(for: id)

        /* genkey */
        // Create the genkey
        let genkey = GroupTool.createGroupKey()

        /* metadata */
        let metadata = try groupService.encryptCurrentMetadata(for: id, with: genkey)

        /* member */
        let currentMemberEntities = GroupMemberOpr.shared.find(id: id)
        let allMembers = currentMemberEntities.map { $0.pubkey }
        let membersGenkey = try groupService.generateMemberEncryptedGenkey(
            encryptKey: userKeyPair,
            genkey: genkey,
            members: allMembers
        )

        /* API request */
        let params = GroupChatUpdateGenkeyRequestParams(
            versionNumber: groupVersionNumber,
            genPubkey: genkey.publicKeyHex,
            memberGenkeyList: membersGenkey,
            metadata: metadata
        )
        let response = try await groupService.updateGroupGenkeyApi(groupId: id, params: params)
        try dbCoordinator.handleGenkeyUpdated(groupId: id, versionNumber: response.versionNumber, encryptedGenkey: response.genkey)
        try dbCoordinator.handleMetadataUpdated(groupId: id, versionNumber: response.versionNumber, owner: response.owner, metadata: response.metadata)

        let endTime = Date()
        let elapsed = endTime.timeIntervalSince(startTime) * 1000  // Convert to milliseconds
        let elapsedString = String(format: "%.2f", elapsed)
        ChatILog("<<GroupHelperUpdateGenkeyTask>> Successfully updated genkey for group \(id) in \(elapsedString) ms")
    }
}
