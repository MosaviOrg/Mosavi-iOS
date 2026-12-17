//
//  GroupMessageTopView.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import Foundation
import MossKit

class GroupMessageTopView: ChatMessageTopView {
    let groupId: String
    init(groupId: String) {
        self.groupId = groupId
        super.init()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        try? GroupMetadataOpr.shared.updateExtraInfo(
            id: groupId,
            lastReadNoticeAt: groupNotice?.createdAt,
            lastReadApplyAt: lastApplyTime
        )
    }

    var groupEntity: GroupMetadataEntity?
    var selfMemberEntity: GroupMemberEntity?
    var groupNotice: GroupNotice.Notice?
    /// Timestamp of the latest join request for this group.
    var lastApplyTime: Int64 = 0

    func reloadData(
        groupEntity: GroupMetadataEntity?,
        selfMemberEntity: GroupMemberEntity?
    ) {
        self.groupEntity = groupEntity
        self.selfMemberEntity = selfMemberEntity
        reloadCellData()
    }

    override func reloadCellData() {
        var result: [ChatMessageTopCellType] = []
        reloadGroupCallData(result: &result)
        reloadGroupRequestData(result: &result)
        reloadNotificationData(result: &result)
        reloadGroupChangeOwnerData(result: &result)
        setCellData(result)
    }

    override func didSelect(cellType: ChatMessageTopCellType) {
        switch cellType {
        case .request:
            try? GroupMetadataOpr.shared.updateExtraInfo(id: groupId, lastReadApplyAt: lastApplyTime)
            delegate?.requestAction?()
        case .notification:
            if let noticeCreatedAt = groupNotice?.createdAt {
                try? GroupMetadataOpr.shared.updateExtraInfo(id: groupId, lastReadNoticeAt: Int64(noticeCreatedAt))
            }
            delegate?.notificationAction?()
        case .groupCall, .groupCallDetail:
            super.didSelect(cellType: cellType)
        case .channelNotification, .channelChangeOwner:
            break
        case .groupChangeOwner:
            let info = groupService?.dbCoordinator.changeOwnerData[groupId]
            if info?.targetPubkey == AccountServiceInstance()?.loginPubkey,
               info?.isExpired == false {
                GroupService.presentGroupChangeOwner(groupId: groupId)
            } else {
                MSAlert.showSingleAlert(title: "group_transfer_recipient_invitation_no_longer_valid_toast".localized)
                reloadCellData()
            }
        }
    }
}

private extension GroupMessageTopView {
    func reloadGroupCallData(result: inout [ChatMessageTopCellType]) {
        guard let myPubkey = AccountServiceInstance()?.loginPubkey else {
            return
        }
        let groupCallData = ChatCallServiceInstance.currentGroupCallData
        let groupCallInfo = groupCallData[groupId]
        callingMembers = groupCallInfo?.map { $0.pubkey }

        let containsMyself = groupCallInfo?.contains(where: { info in
            return info.pubkey == myPubkey && info.status == .calling
        })
        // The member list may be empty during the empty-room grace period; the banner and join entry are still provided while the group entry exists.
        if groupCallInfo != nil, containsMyself == false {
            result.append(showCallingDetail ? .groupCallDetail : .groupCall)
        } else {
            showCallingDetail = false
        }
    }

    func reloadGroupRequestData(result: inout [ChatMessageTopCellType]) {
        lastApplyTime = groupService?.latestJoinRequestTime(for: groupId) ?? 0
        let lastReadApplyAt = groupEntity?.lastReadApplyAt
        let unread = groupService?.unreadJoinRequest(for: groupId, lastReadApplyAt: lastReadApplyAt)
        if unread == true {
            result.append(.request)
            requestCount = groupService?.countJoinRequests(for: groupId) ?? 0
        } else {
            requestCount = 0
        }
    }

    func reloadNotificationData(result: inout [ChatMessageTopCellType]) {
        if let notice = groupEntity?.notice {
            groupNotice = GroupNotice.decodeNotice(from: notice)
        } else {
            groupNotice = nil
        }
        notificationText = groupNotice?.content

        if let notificationText, notificationText.count > 0 {
            if let lastReadNoticeAt = groupEntity?.lastReadNoticeAt,
               let noticeCreatedAt = groupNotice?.createdAt {
                if noticeCreatedAt > lastReadNoticeAt {
                    result.append(.notification)
                }
            } else {
                result.append(.notification)
            }
        }
    }

    func reloadGroupChangeOwnerData(result: inout [ChatMessageTopCellType]) {
        guard let info = groupService?.dbCoordinator.changeOwnerData[groupId] else {
            return
        }
        guard selfMemberEntity != nil else {
            return
        }
        if info.targetPubkey == AccountServiceInstance()?.loginPubkey,
           info.isExpired == false {
            result.append(.groupChangeOwner)
        }
    }
}
