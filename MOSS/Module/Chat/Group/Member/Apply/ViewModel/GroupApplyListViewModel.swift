//
//  GroupApplyListViewModel.swift
//  MOSS
//

import MossClientDB

class GroupApplyListViewModel {

    let groupId: String
    init(groupId: String) {
        self.groupId = groupId
    }

    private(set) var applyData: [ChatMemberModel] = []
    private var page: Int = 1
    private(set) var hasMore: Bool = true
    private let pageSize: Int = 500

    func loadApplyList() async {
        guard let apiService = groupApiService else {
            hasMore = false
            return
        }
        do {
            let response = try await apiService.groupJoinRequestList(groupId: groupId, page: page, pageSize: pageSize)
            hasMore = response.hasMore
            page += 1
            var _applyData: [ChatMemberModel] = []
            response.list.forEach { info in
                let model = GroupChatMemberModel(
                    pubkey: info.applicantPubkey,
                    groupId: groupId
                )
                _applyData.append(model)
            }
            self.applyData = _applyData
        } catch {
            ChatELog("LoadApplyList error: \(error)")
        }
    }

    func applyMember(selected pubkeyList: [String]) async throws {
        do {
            if pubkeyList.count > 0 {
                try await groupService?.addMemberV2(id: groupId, members: pubkeyList)
            }
            // Clear the apply list
            try? GroupApplyOpr.shared.delete(id: groupId)
        } catch {
            ChatELog("ApplyMember error: \(error)")
            throw error
        }
    }

    func applyMemberV2(selected pubkeyList: [String]) async throws {
        // Filter the unselected members out of applyData
        let rejectedMembers = applyData.filter { !pubkeyList.contains($0.pubkey) }.map { $0.pubkey }
        try await groupService?.handleJoinRequests(groupId: groupId, approvedMembers: pubkeyList, rejectedMembers: rejectedMembers)
    }
}
