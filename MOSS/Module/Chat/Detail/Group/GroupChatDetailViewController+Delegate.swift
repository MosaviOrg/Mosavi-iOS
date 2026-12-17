//
//  GroupChatDetailViewController+Delegate.swift
//  MOSS
//

import MossClientUI
import Foundation

extension GroupChatDetailViewController: UITableViewDataSource, UITableViewDelegate {

    private static let MaxRowCountOfMember = 4

    private var rowNumberOfMember: Int {
        let memberCount = memberPubkeyList?.count ?? 0
        var totalCount = memberCount
        if selfMemberEntity?.role == .member {
            // share or add
            totalCount = memberCount + 1
        } else {
            // add and remove
            totalCount = memberCount + 2
        }
        let numberOfRow = (totalCount + 4) / 5
        return numberOfRow
    }

    var cellData: [ChatDetailCellType] {
        let role = selfMemberEntity?.role
        var result = [ChatDetailCellType]()
        guard selfMemberEntity != nil else {
            // Self is not in this group
            result.append(contentsOf: [.block, .groupRemark, .block])
            result.append(contentsOf: [.searchHistoty, .block])
            result.append(contentsOf: [.mute, .sticky, .groupSaveToContacts, .block])
            result.append(contentsOf: [.groupMyAlias, .groupOnScreenNames, .block])
            result.append(contentsOf: [.clearHistory, .block])
            result.append(contentsOf: [.groupDelete, .block])
            return result
        }
        if rowNumberOfMember > Self.MaxRowCountOfMember {
            result.append(contentsOf: [.groupMember, .groupMoreMember, .block])
        } else {
            result.append(contentsOf: [.groupMember, .block])
        }
        result.append(contentsOf: [.groupInfo, .groupQRCode, .groupNotice])
        if role == .member {
            result.append(contentsOf: [.groupRemark, .block])
        } else {
            // Group owner or admins can manage this group
            result.append(contentsOf: [.groupManage, .groupRemark, .block])
        }
        result.append(contentsOf: [.searchHistoty, .block])
        // Burn after read
        result.append(.burnAfterReadTTL)
        if let ttl = chatEntity?.metadata?.barTTL, ttl > 0 {
            result.append(.burnAfterReadTTLSubCell)
        }
        result.append(contentsOf: [.mute, .sticky, .groupSaveToContacts, .block])
        result.append(contentsOf: [.groupMyAlias, .groupOnScreenNames, .block])
        result.append(contentsOf: [.clearHistory, .block])
        result.append(contentsOf: [.report, .block])
        // Members and admins can leave the group directly
        if role == .member || role == .admin {
            result.append(contentsOf: [.groupLeave, .block])
        }
        return result
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return cellData.count
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let cellType = cellData[indexPath.row]
        if cellType == .groupMember {
            return Double(min(rowNumberOfMember, Self.MaxRowCountOfMember)) * ChatDetailBaseUI.Cell.userHeight
        } else if cellType == .groupNotice {
            return ChatDetailNoticeCell.cellHeight(groupEntity: groupEntity)
        } else {
            return cellType.cellHeight
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cellType = cellData[indexPath.row]
        let nextCellType = cellData.value(of: indexPath.row + 1)
        let cell = tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)
        if var detailCell = cell as? ChatDetailCellProtocol {
            detailCell.delegate = self
            detailCell.cellType = cellType
            detailCell.updateChat(chatEntity: chatEntity)
            detailCell.updateGroup(groupEntity: groupEntity)
            detailCell.updateSelfMember(memberEntity: selfMemberEntity)
            detailCell.hideSeparatorLine(isHidden: nextCellType == .block)
        }
        if let memberCell = cell as? ChatDetailMemberCell {
            memberCell.memberPubkeyList = memberPubkeyList ?? []
            memberCell.updateUI()
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cellType = cellData[indexPath.row]
        switch cellType {
        case .groupMoreMember:
            enterGroupMemberList()
        case .groupInfo:
            enterGroupInfoEditPage()
        case .groupNotice:
            enterGroupNoticePage()
        case .groupQRCode:
            enterGroupQRcodePage()
        case .groupManage:
            enterGroupManagePage()
        case .groupRemark:
            enterGroupRemarkPage()
        case .groupMyAlias:
            enterGroupMyAliasPage()
        case .groupLeave:
            showLeaveGroupSheet()
        case .groupDelete:
            showDeleteGroupSheet()
        case .searchHistoty:
            enterGroupSearchHistoryPage()
        case .clearHistory:
            showClearHistorySheet()
        case .report:
            showReportSheet()
        case .burnAfterReadTTLSubCell:
            presentBurnAfterReadTTL()
        default:
            break
        }
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        if offsetY < 0 {
            headerBackView.top = offsetY
            headerBackView.height = abs(offsetY)
        }
    }
}

extension GroupChatDetailViewController: ChatDetailCellDelegate {
    func didTapMember(pubkey: String) {
        ContactServiceInstance()?.pushContactProfile(with: pubkey)
    }
    
    func didTapAddMember() {
        presentAddMemberPage()
    }

    func didChangeMute(enabled: Bool) {
        muteAction(isMute: enabled)
    }

    func didChangeSticky(enabled: Bool) {
        stickyAction(isSticky: enabled)
    }

    func burnAfterReadTTLAction(enable: Bool) {
        if enable {
            presentBurnAfterReadTTL()
        } else {
            closeBurnAfterRead()
        }
    }

    func didTapRemoveMember() {
        presentRemoveMemberPage()
    }

    func groupMemberCellShareAction() {
        presentShareGroupPage()
    }

    func didChangeSaveToContacts(enabled: Bool) {
        saveToContactsAction(enable: enabled)
    }

    func didChangeOnScreenNames(enabled: Bool) {
        onScreenNamesAction(enable: enabled)
    }
}
