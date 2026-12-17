//
//  ChannelMessageTopView.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import Foundation
import MossKit

class ChannelMessageTopView: ChatMessageTopView {
    let channelId: String
    init(channelId: String) {
        self.channelId = channelId
        super.init()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var channelEntity: ChannelMetadataEntity?
    var selfMemberEntity: ChannelMemberEntity?
    var channelNotice: GroupNotice.Notice?

    deinit {
        try? ChannelMetadataOpr.shared.updateExtraInfo(
            id: channelId,
            lastReadNoticeAt: channelNotice?.createdAt
        )
    }

    func reloadData(
        channelEntity: ChannelMetadataEntity?,
        selfMemberEntity: ChannelMemberEntity?
    ) {
        self.channelEntity = channelEntity
        self.selfMemberEntity = selfMemberEntity
        reloadCellData()
    }

    override func reloadCellData() {
        var result: [ChatMessageTopCellType] = []
        reloadChannelNotificationData(result: &result)
        reloadChannelChangeOwnerData(result: &result)
        setCellData(result)
    }

    override func didSelect(cellType: ChatMessageTopCellType) {
        switch cellType {
        case .channelNotification:
            if let noticeCreatedAt = channelNotice?.createdAt {
                try? ChannelMetadataOpr.shared.updateExtraInfo(id: channelId, lastReadNoticeAt: noticeCreatedAt)
            }
            delegate?.notificationAction?()
        case .channelChangeOwner:
            let info = channelService?.dbCoordinator.ownerTransferData[channelId]
            if info?.targetPubkey == AccountServiceInstance()?.loginPubkey,
               info?.isExpired == false {
                ChannelService.presentChannelChangeOwner(channelId: channelId)
            } else {
                MSAlert.showSingleAlert(title: "channel_transfer_recipient_invitation_no_longer_valid_toast".localized)
                reloadCellData()
            }
        default:
            super.didSelect(cellType: cellType)
        }
    }
}

private extension ChannelMessageTopView {
    func reloadChannelNotificationData(result: inout [ChatMessageTopCellType]) {
        if let notice = channelEntity?.notice {
            channelNotice = GroupNotice.decodeNotice(from: notice)
        } else {
            channelNotice = nil
        }
        notificationText = channelNotice?.content

        if let notificationText, notificationText.count > 0 {
            if let lastReadNoticeAt = channelEntity?.lastReadNoticeAt,
               let noticeCreatedAt = channelNotice?.createdAt {
                if noticeCreatedAt > lastReadNoticeAt {
                    result.append(.channelNotification)
                }
            } else {
                result.append(.channelNotification)
            }
        }
    }

    func reloadChannelChangeOwnerData(result: inout [ChatMessageTopCellType]) {
        guard let info = channelService?.dbCoordinator.ownerTransferData[channelId] else {
            return
        }
        guard selfMemberEntity != nil else {
            return
        }
        if info.targetPubkey == AccountServiceInstance()?.loginPubkey,
           info.isExpired == false {
            result.append(.channelChangeOwner)
        }
    }
}
