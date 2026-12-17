//
//  GroupChatActionData.swift
//  MOSS
//

/// Group join application info, key: groupId
typealias GroupApplyInfoData = [String: GroupApplyInfo]
struct GroupApplyInfo: Codable {
    /// Latest join application timestamp in ms
    let latestApplyAt: Int64
    let pendingCount: Int
}

/// Group notification info
struct GroupNotificationInfo: Codable {
    let unreadCount: Int
    let hasUnread: Bool
    let syncAt: Int64
    let latestNoticeAt: Int64
}

enum GroupChatCommonActionData: Decodable {
    // ↓↓↓ Operations ↓↓↓
    case create(GroupChatCreateResponse)
    case updateMetadata(GroupChatUpdateMetadataResponse)
    case genkeyUpdate(GroupChatUpdateGenkeyResponse)
    case updateAlias(GroupChatMemberCommonResponseData)
    case disbandGroup(GroupChatDisbandResponse)

    // ↓↓↓ Members ↓↓↓
    case addMember(GroupChatMemberCommonResponseData)
    case removeMember(GroupChatMemberCommonResponseData)
    case memberInviteNoReview(GroupChatMemberCommonResponseData)
    case memberJoin(GroupChatMemberCommonResponseData)
    case acceptJoinRequest(GroupChatMemberCommonResponseData)
    case addAdmin(GroupChatUpdateAdminResponse)
    case removeAdmin(GroupChatUpdateAdminResponse)
    case memberQuit(GroupChatMemberCommonResponseData)
    case applyOwner([GroupChatApplyChangeOwnerResponse])
    case changeOwner(GroupChatChangeOwnerResponse)

    // ↓↓↓ Group applications ↓↓↓
    case updateApplyInfo(GroupApplyInfoData)
    case updateApplyInfoList(GroupApplyInfoData)

    // ↓↓↓ Group notifications ↓↓↓

    case groupNotification(GroupNotificationInfo)

    // MARK: - Computed Properties

    var action: String {
        return Mirror(reflecting: self).children.first?.label ?? String(describing: self)
    }

    private enum CodingKeys: String, CodingKey {
        case action
        case data
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let action = try container.decode(GroupChatAction.self, forKey: .action)

        switch action {
        case .create:
            let response = try container.decode(GroupChatCreateResponse.self, forKey: .data)
            self = .create(response)
        case .updateMetadata:
            let response = try container.decode(GroupChatUpdateMetadataResponse.self, forKey: .data)
            self = .updateMetadata(response)
        case .genkeyUpdate:
            let response = try container.decode(GroupChatUpdateGenkeyResponse.self, forKey: .data)
            self = .genkeyUpdate(response)
        case .updateAlias:
            let response = try container.decode(GroupChatMemberCommonResponseData.self, forKey: .data)
            self = .updateAlias(response)
        case .disbandGroup:
            let response = try container.decode(GroupChatDisbandResponse.self, forKey: .data)
            self = .disbandGroup(response)
        case .addMember:
            let response = try container.decode(GroupChatMemberCommonResponseData.self, forKey: .data)
            self = .addMember(response)
        case .removeMember:
            let response = try container.decode(GroupChatMemberCommonResponseData.self, forKey: .data)
            self = .removeMember(response)
        case .memberInviteNoReview:
            let response = try container.decode(GroupChatMemberCommonResponseData.self, forKey: .data)
            self = .memberInviteNoReview(response)
        case .memberJoin:
            let response = try container.decode(GroupChatMemberCommonResponseData.self, forKey: .data)
            self = .memberJoin(response)
        case .acceptJoinRequest:
            let response = try container.decode(GroupChatMemberCommonResponseData.self, forKey: .data)
            self = .acceptJoinRequest(response)
        case .addAdmin:
            let response = try container.decode(GroupChatUpdateAdminResponse.self, forKey: .data)
            self = .addAdmin(response)
        case .removeAdmin:
            let response = try container.decode(GroupChatUpdateAdminResponse.self, forKey: .data)
            self = .removeAdmin(response)
        case .memberQuit:
            let response = try container.decode(GroupChatMemberCommonResponseData.self, forKey: .data)
            self = .memberQuit(response)
        case .applyOwner:
            let response = try container.decode([GroupChatApplyChangeOwnerResponse].self, forKey: .data)
            self = .applyOwner(response)
        case .changeOwner:
            let response = try container.decode(GroupChatChangeOwnerResponse.self, forKey: .data)
            self = .changeOwner(response)
        case .updateApplyInfo:
            let infoData = try container.decode(GroupApplyInfoData.self, forKey: .data)
            self = .updateApplyInfo(infoData)
        case .updateApplyInfoList:
            let infoData = try container.decode(GroupApplyInfoData.self, forKey: .data)
            self = .updateApplyInfoList(infoData)
        case .groupNotification:
            let notificationInfo = try container.decode(GroupNotificationInfo.self, forKey: .data)
            self = .groupNotification(notificationInfo)
        }
    }
}
