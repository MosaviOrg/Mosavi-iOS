//
//  ChannelApiNoticeResponse.swift
//  MOSS
//

/// Channel notification type
enum ChannelNoticeType: String, Codable {
    case ownerTransfer = "owner_transfer"
}

/// Channel notification list response data
struct ChannelNoticeListResponseData: Codable {
    let unreadCount: Int
    let notices: [Notice]

    struct Notice: Codable {
        let noticeId: String
        let noticeType: ChannelNoticeType
        let content: ChannelNoticeContent
    }
}

struct ChannelNoticeContent: Codable {
    let channelId: String
    let applyId: String
    let fromOwnerPubkey: String
    let fromName: String?
    let toOwnerPubkey: String
    let toName: String?
    let status: ChannelTransferOwnerStatus
    let createdAt: Int64
    let expiredAt: Int64
}

/// Delete channel notification response data
struct ChannelNoticeDeleteResponseData: Codable {
    let deletedCount: Int
}
