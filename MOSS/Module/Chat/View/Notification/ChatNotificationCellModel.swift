//
//  ChatNotificationCellModel.swift
//  MOSS
//

import MossClientDB
import Foundation
import MossKit
import UIKit
import MossClientUI

struct ChatNotificationCellModel {
    private static let titleLeading: CGFloat = 16 + 38 + 16
    private static let statusTrailing: CGFloat = 16
    private static let infoStatusSpacing: CGFloat = 8
    private static let minCellHeight: CGFloat = 72
    private static let expandedCellHeight: CGFloat = 94

    private static let detailFont = UIFont.pingFangRegular(ofSize: .bodySmall)
    private static let statusFont = UIFont.pingFangRegular(ofSize: .bodySmall)

    enum Status {
        case pending
        case canceled
        case accepted
        case rejected
        case expired
    }

    enum NoticeType {
        case ownerTransfer
    }

    struct StatusTextSet {
        let pending: String
        let canceled: String
        let accepted: String
        let rejected: String
        let expired: String
    }

    let noticeId: String
    let noticeType: NoticeType
    let chatId: String
    let chatName: String
    let chatAvatarURL: URL?
    let avatarPlaceholder: UIImage
    let detailText: String
    let statusTexts: StatusTextSet
    let createdAt: Date
    let expiredAt: Date
    var status: Status
    var cachedCellHeight: CGFloat = 72

    init(notice: GroupChatNoticeListResponse.Notice) {
        let groupId = notice.content.groupId
        let groupEntity = GroupMetadataOpr.shared.find(id: groupId)
        let groupName = groupEntity?.groupName ?? groupId
        let isTransferRecipient = notice.content.toOwnerPubkey == AccountServiceInstance()?.loginPubkey
        let transferDisplayPubkey = isTransferRecipient ? notice.content.fromOwnerPubkey : notice.content.toOwnerPubkey
        let transferDisplayName = GroupMemberOpr.shared.findGroupUserName(groupId: groupId, pubkey: transferDisplayPubkey)

        self.init(
            noticeId: notice.noticeId,
            noticeType: Self.noticeType(from: notice.noticeType),
            chatId: groupId,
            chatName: groupName,
            chatAvatarURL: groupEntity?.avatarURL,
            avatarPlaceholder: .defaultGroupAvatar,
            detailText: Self.groupTransferDetailText(
                isTransferRecipient: isTransferRecipient,
                transferDisplayName: transferDisplayName
            ),
            statusTexts: Self.groupTransferStatusTexts(isTransferRecipient: isTransferRecipient),
            createdAt: Self.date(from: notice.content.createdAt),
            expiredAt: Self.date(from: notice.content.expiredAt),
            status: Self.status(from: notice.content.status)
        )
    }

    init(notice: ChannelNoticeListResponseData.Notice) {
        let channelId = notice.content.channelId
        let channelEntity = ChannelMetadataOpr.shared.find(id: channelId)
        let channelName = channelEntity?.name ?? channelId
        let isTransferRecipient = notice.content.toOwnerPubkey == AccountServiceInstance()?.loginPubkey
        let transferDisplayPubkey = isTransferRecipient ? notice.content.fromOwnerPubkey : notice.content.toOwnerPubkey
        let transferDisplayName = Self.channelTransferDisplayName(
            notice: notice,
            isTransferRecipient: isTransferRecipient,
            fallbackPubkey: transferDisplayPubkey
        )

        self.init(
            noticeId: notice.noticeId,
            noticeType: Self.noticeType(from: notice.noticeType),
            chatId: channelId,
            chatName: channelName,
            chatAvatarURL: channelEntity?.avatarURL,
            avatarPlaceholder: .defaultChannelAvatar,
            detailText: Self.channelTransferDetailText(
                isTransferRecipient: isTransferRecipient,
                transferDisplayName: transferDisplayName
            ),
            statusTexts: Self.groupTransferStatusTexts(isTransferRecipient: isTransferRecipient),
            createdAt: Self.date(from: notice.content.createdAt),
            expiredAt: Self.date(from: notice.content.expiredAt),
            status: Self.status(from: notice.content.status)
        )
    }

    private init(
        noticeId: String,
        noticeType: NoticeType,
        chatId: String,
        chatName: String,
        chatAvatarURL: URL?,
        avatarPlaceholder: UIImage,
        detailText: String,
        statusTexts: StatusTextSet,
        createdAt: Date,
        expiredAt: Date,
        status: Status
    ) {
        self.noticeId = noticeId
        self.noticeType = noticeType
        self.chatId = chatId
        self.chatName = chatName
        self.chatAvatarURL = chatAvatarURL
        self.avatarPlaceholder = avatarPlaceholder
        self.detailText = detailText
        self.statusTexts = statusTexts
        self.createdAt = createdAt
        self.expiredAt = expiredAt
        self.status = status
        self.cachedCellHeight = cellHeight(containerWidth: UIScreen.main.bounds.width)
    }

    var titleText: String {
        return "[\(chatName)]"
    }

    var timeText: String {
        return TimeTextFormatter.normalSecondTimeText(time: createdAt)
    }

    var statusText: String {
        switch status {
        case .pending:
            return statusTexts.pending
        case .canceled:
            return statusTexts.canceled
        case .accepted:
            return statusTexts.accepted
        case .rejected:
            return statusTexts.rejected
        case .expired:
            return statusTexts.expired
        }
    }

    var statusColor: UIColor {
        switch status {
        case .pending, .accepted:
            return .brand7
        case .canceled, .rejected, .expired:
            return .error6
        }
    }

    func cellHeight(containerWidth: CGFloat) -> CGFloat {
        let statusWidth = ceil(
            statusText.boundingRect(
                ofAttributes: [.font: Self.statusFont],
                size: CGSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
            ).width
        )
        let detailMaxWidth = containerWidth
            - Self.titleLeading
            - Self.infoStatusSpacing
            - statusWidth
            - Self.statusTrailing
        if detailMaxWidth <= 0 {
            return Self.minCellHeight
        }
        let detailHeight = ceil(
            detailText.boundingRect(
                ofAttributes: [.font: Self.detailFont],
                size: CGSize(width: detailMaxWidth, height: .greatestFiniteMagnitude)
            ).height
        )
        let oneLineHeight = ceil(
            "A".boundingRect(
                ofAttributes: [.font: Self.detailFont],
                size: CGSize(width: detailMaxWidth, height: .greatestFiniteMagnitude)
            ).height
        )
        return detailHeight > oneLineHeight + 0.1 ? Self.expandedCellHeight : Self.minCellHeight
    }

    mutating func updateCachedCellHeight(containerWidth: CGFloat) {
        cachedCellHeight = cellHeight(containerWidth: containerWidth)
    }
}

private extension ChatNotificationCellModel {
    static func noticeType(from noticeType: GroupChatNoticeType) -> NoticeType {
        switch noticeType {
        case .ownerTransfer:
            return .ownerTransfer
        }
    }

    static func noticeType(from noticeType: ChannelNoticeType) -> NoticeType {
        switch noticeType {
        case .ownerTransfer:
            return .ownerTransfer
        }
    }

    static func status(from status: GroupChatNoticeStatus) -> Status {
        switch status {
        case .pending:
            return .pending
        case .canceled:
            return .canceled
        case .accepted:
            return .accepted
        case .rejected:
            return .rejected
        case .expired:
            return .expired
        }
    }

    static func status(from status: ChannelTransferOwnerStatus) -> Status {
        switch status {
        case .pending:
            return .pending
        case .canceled:
            return .canceled
        case .accepted:
            return .accepted
        case .rejected:
            return .rejected
        case .expired:
            return .expired
        }
    }

    static func groupTransferDetailText(
        isTransferRecipient: Bool,
        transferDisplayName: String
    ) -> String {
        if isTransferRecipient {
            return "contacts_tab_group_notices_group_transfer_notice_content_recipient".localizedFormat(transferDisplayName)
        } else {
            return "contacts_tab_group_notices_group_transfer_notice_content_initiator".localizedFormat(transferDisplayName)
        }
    }

    static func channelTransferDetailText(
        isTransferRecipient: Bool,
        transferDisplayName: String
    ) -> String {
        if isTransferRecipient {
            return "contacts_tab_channel_notices_channel_transfer_notice_content_recipient".localizedFormat(transferDisplayName)
        } else {
            return "contacts_tab_channel_notices_channel_transfer_notice_content_initiator".localizedFormat(transferDisplayName)
        }
    }

    static func channelTransferDisplayName(
        notice: ChannelNoticeListResponseData.Notice,
        isTransferRecipient: Bool,
        fallbackPubkey: String
    ) -> String {
        let apiDisplayName = isTransferRecipient ? notice.content.fromName : notice.content.toName
        if let apiDisplayName = apiDisplayName?.trimmed,
           !apiDisplayName.isEmpty {
            return apiDisplayName
        }
        return ChannelMemberOpr.shared.findChannelUserName(
            channelId: notice.content.channelId,
            pubkey: fallbackPubkey
        )
    }

    static func groupTransferStatusTexts(
        isTransferRecipient: Bool
    ) -> StatusTextSet {
        if isTransferRecipient {
            return StatusTextSet(
                pending: "contacts_tab_group_notices_group_transfer_status_pending_recipient".localized,
                canceled: "contacts_tab_group_notices_group_transfer_status_withdrawn_recipient".localized,
                accepted: "contacts_tab_group_notices_group_transfer_status_accepted_recipient".localized,
                rejected: "contacts_tab_group_notices_group_transfer_status_declined_recipient".localized,
                expired: "contacts_tab_group_notices_group_transfer_status_expired".localized
            )
        } else {
            return StatusTextSet(
                pending: "contacts_tab_group_notices_group_transfer_status_pending_initiator".localized,
                canceled: "contacts_tab_group_notices_group_transfer_status_withdrawn_initiator".localized,
                accepted: "contacts_tab_group_notices_group_transfer_status_accepted_initiator".localized,
                rejected: "contacts_tab_group_notices_group_transfer_status_declined_initiator".localized,
                expired: "contacts_tab_group_notices_group_transfer_status_expired".localized
            )
        }
    }

    static func date(from timestamp: Int64) -> Date {
        // API has used second timestamps, but keep compatibility with millisecond payloads.
        let value = TimeInterval(timestamp > 1_000_000_000_000 ? timestamp / 1000 : timestamp)
        return Date(timeIntervalSince1970: value)
    }
}
