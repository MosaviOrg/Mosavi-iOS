//
//  ChannelAdminListViewModel.swift
//  MOSS
//

import MossClientDB
import MossClientRelay

final class ChannelAdminListViewModel {
    let channelId: String

    init(channelId: String) {
        self.channelId = channelId
        updateAdminList()
    }

    var selfMemberEntity: ChannelMemberEntity?
    var isSelfOwner: Bool {
        return selfMemberEntity?.role == .owner
    }

    var adminEntities: [ChannelMemberEntity] = []
    var adminPubkeys: [String] {
        return adminEntities.map { $0.pubkey }
    }
    var adminInfos: [ChatAdminListMemberInfo] = []

    func updateAdminList() {
        selfMemberEntity = ChannelMemberOpr.shared.findSelf(channelId: channelId)
        adminEntities = ChannelMemberOpr.shared.findAdmins(id: channelId)
        adminInfos = adminEntities.map { entity in
            let pubkey = entity.pubkey
            enqueueMetadataFetch(pubkey: pubkey)
            let name = ChannelMemberOpr.shared.findChannelUserName(channelId: channelId, pubkey: pubkey)
            let avatarUrl = UserMetadataOpr.shared.findAvatarUrl(pubkey: pubkey)
            return ChatAdminListMemberInfo(pubkey: pubkey, name: name, avatarUrl: avatarUrl)
        }
    }

    private func enqueueMetadataFetch(pubkey: String) {
        let userEntity = UserMetadataOpr.shared.find(pubkey: pubkey)
        metadataFetchQueue.add(pubkey: pubkey, lastFetchAt: userEntity?.lastFetchAt)
    }
}

extension ChannelAdminListViewModel: ChatAdminListMemberDataSource {
    private var canManageAdmin: Bool {
        return isSelfOwner
    }

    var adminManagementState: ChatAdminListManagementState {
        guard canManageAdmin else {
            return .readOnly
        }
        let maxCount = AppSettings.Chat.channelAdminMaxCount
        guard adminEntities.count < maxCount else {
            return .addLimitReached(maxCount: maxCount)
        }
        return .editable
    }

    var adminMemberInfos: [ChatAdminListMemberInfo] {
        return adminInfos
    }
}
