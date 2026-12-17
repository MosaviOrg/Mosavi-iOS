//
//  GroupAdminListViewModel.swift
//  MOSS
//

import MossClientDB
import MossClientRelay

class GroupAdminListViewModel {
    let groupId: String
    init(groupId: String) {
        self.groupId = groupId

        selfMemberEntity = GroupMemberOpr.shared.findSelf(groupId: groupId)
        updateAdminList()
    }

    var selfMemberEntity: GroupMemberEntity?
    var isSelfOwner: Bool {
        return selfMemberEntity?.role == .owner
    }

    var adminEntities: [GroupMemberEntity] = []
    var adminPubkeys: [String] {
        return adminEntities.map { $0.pubkey }
    }
    var adminInfos: [ChatAdminListMemberInfo] = []

    func updateAdminList() {
        selfMemberEntity = GroupMemberOpr.shared.findSelf(groupId: groupId)
        adminEntities = GroupMemberOpr.shared.findAdmins(id: groupId)
        adminInfos = adminEntities.map { entity in
            let pubkey = entity.pubkey
            enqueueMetadataFetch(pubkey: pubkey)
            let name = GroupMemberOpr.shared.findGroupUserName(groupId: groupId, pubkey: pubkey)
            let avatarUrl = UserMetadataOpr.shared.findAvatarUrl(pubkey: pubkey)
            return ChatAdminListMemberInfo(pubkey: pubkey, name: name, avatarUrl: avatarUrl)
        }
    }

    private func enqueueMetadataFetch(pubkey: String) {
        let userEntity = UserMetadataOpr.shared.find(pubkey: pubkey)
        metadataFetchQueue.add(pubkey: pubkey, lastFetchAt: userEntity?.lastFetchAt)
    }
}

extension GroupAdminListViewModel: ChatAdminListMemberDataSource {
    var adminManagementState: ChatAdminListManagementState {
        guard isSelfOwner else {
            return .readOnly
        }
        let maxCount = AppSettings.Chat.groupAdminMaxCount
        guard adminEntities.count < maxCount else {
            return .addLimitReached(maxCount: maxCount)
        }
        return .editable
    }

    var adminMemberInfos: [ChatAdminListMemberInfo] {
        return adminInfos
    }
}
