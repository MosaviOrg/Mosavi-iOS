//
//  ChannelChatActionData.swift
//  MOSS
//

/// Metadata push payload; some member-leave scenarios carry the latest owner/admin member snapshot.
struct ChannelMetadataActionPayload: Codable {
    let metadata: ChannelApiMetadata
    let memberList: [ChannelApiMember]?
}

/// Push payload containing only memberList
struct ChannelMemberListActionPayload: Codable {
    let memberList: [ChannelApiMember]
}

/// Push payload containing only channelId
struct ChannelChannelIdActionPayload: Codable {
    let channelId: String
}

/// Member left / removed push payload
struct ChannelMemberRemovedActionPayload: Codable {
    let channelId: String
    let member: ChannelApiMember
}

/// Channel notification info (Contacts tab red dot snapshot)
struct ChannelNotificationInfo: Codable {
    let unreadCount: Int
    let hasUnread: Bool
    let syncAt: Int64
    let latestNoticeAt: Int64
}

enum ChannelChatCommonActionData: Decodable {
    case createChannel(ChannelApiData)
    case addMember(ChannelApiData)
    case memberJoin(ChannelApiData)
    case updateMetadata(ChannelMetadataActionPayload)
    case removeMember(ChannelMemberRemovedActionPayload)
    case memberQuit(ChannelMemberRemovedActionPayload)
    case updateMember(ChannelMemberListActionPayload)
    case addBlock(ChannelChannelIdActionPayload)
    case transferOwner(ChannelTransferOwnerResponseData)
    case channelNotification(ChannelNotificationInfo)
    case unknown(String)

    var action: String {
        switch self {
        case .createChannel:
            return ChannelChatAction.createChannel.rawValue
        case .addMember:
            return ChannelChatAction.addMember.rawValue
        case .memberJoin:
            return ChannelChatAction.memberJoin.rawValue
        case .updateMetadata:
            return ChannelChatAction.updateMetadata.rawValue
        case .removeMember:
            return ChannelChatAction.removeMember.rawValue
        case .memberQuit:
            return ChannelChatAction.memberQuit.rawValue
        case .updateMember:
            return ChannelChatAction.updateMember.rawValue
        case .addBlock:
            return ChannelChatAction.addBlock.rawValue
        case .transferOwner:
            return ChannelChatAction.transferOwner.rawValue
        case .channelNotification:
            return ChannelChatAction.channelNotification.rawValue
        case .unknown(let action):
            return action
        }
    }

    private enum CodingKeys: String, CodingKey {
        case action
        case data
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let actionRaw = try container.decode(String.self, forKey: .action)
        guard let action = ChannelChatAction(rawValue: actionRaw) else {
            self = .unknown(actionRaw)
            return
        }

        switch action {
        case .createChannel:
            let payload = try container.decode(ChannelApiData.self, forKey: .data)
            self = .createChannel(payload)
        case .addMember:
            let payload = try container.decode(ChannelApiData.self, forKey: .data)
            self = .addMember(payload)
        case .memberJoin:
            let payload = try container.decode(ChannelApiData.self, forKey: .data)
            self = .memberJoin(payload)
        case .updateMetadata:
            let payload = try container.decode(ChannelMetadataActionPayload.self, forKey: .data)
            self = .updateMetadata(payload)
        case .removeMember:
            let payload = try container.decode(ChannelMemberRemovedActionPayload.self, forKey: .data)
            self = .removeMember(payload)
        case .memberQuit:
            let payload = try container.decode(ChannelMemberRemovedActionPayload.self, forKey: .data)
            self = .memberQuit(payload)
        case .updateMember:
            let payload = try container.decode(ChannelMemberListActionPayload.self, forKey: .data)
            self = .updateMember(payload)
        case .addBlock:
            let payload = try container.decode(ChannelChannelIdActionPayload.self, forKey: .data)
            self = .addBlock(payload)
        case .transferOwner:
            let payload = try container.decode(ChannelTransferOwnerResponseData.self, forKey: .data)
            self = .transferOwner(payload)
        case .channelNotification:
            let payload = try container.decode(ChannelNotificationInfo.self, forKey: .data)
            self = .channelNotification(payload)
        }
    }
}
