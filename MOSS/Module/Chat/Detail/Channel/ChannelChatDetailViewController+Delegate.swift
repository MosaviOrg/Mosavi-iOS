//
//  ChannelChatDetailViewController+Delegate.swift
//  MOSS
//

import MossClientUI
import Foundation

extension ChannelChatDetailViewController: UITableViewDataSource, UITableViewDelegate {
    var cellData: [ChatDetailCellType] {
        var result = [ChatDetailCellType]()

        guard selfMemberEntity != nil else {
            // Self is not in this channel
            result.append(contentsOf: [.block, .channelRemark, .block])
            result.append(contentsOf: [.searchHistoty, .block])
            result.append(contentsOf: [.mute, .sticky, .channelSaveToContacts, .block])
            result.append(contentsOf: [.channelMyAlias, .channelOnScreenNames, .block])
            result.append(contentsOf: [.clearHistory, .block])
            result.append(contentsOf: [.channelDelete, .block])
            return result
        }

        let role = selfMemberEntity?.role

        result.append(contentsOf: [.channelInfo, .channelMember, .channelQRCode, .channelNotice])
        if role == .owner || role == .admin {
            result.append(contentsOf: [.channelManage, .channelRemark, .block])
        } else {
            result.append(contentsOf: [.channelRemark, .block])
        }
        result.append(contentsOf: [.searchHistoty, .block])
        result.append(contentsOf: [.mute, .sticky, .channelSaveToContacts, .block])
        result.append(contentsOf: [.channelMyAlias, .channelOnScreenNames, .block])
        result.append(contentsOf: [.clearHistory, .block])
        result.append(contentsOf: [.report, .block])
        if role == .member || role == .admin {
            result.append(contentsOf: [.channelLeave, .block])
        }
        return result
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return cellData.count
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let cellType = cellData[indexPath.row]
        if cellType == .channelNotice {
            return ChatDetailNoticeCell.cellHeight(channelEntity: channelEntity)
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
            detailCell.updateChannel(channelEntity: channelEntity)
            detailCell.updateSelfChannelMember(memberEntity: selfMemberEntity)
            detailCell.hideSeparatorLine(isHidden: nextCellType == .block)
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cellType = cellData[indexPath.row]
        switch cellType {
        case .channelMember:
            enterChannelMemberList()
        case .channelInfo:
            enterChannelInfoEditPage()
        case .channelQRCode:
            enterChannelQRCodePage()
        case .channelNotice:
            enterChannelNoticePage()
        case .channelManage:
            enterChannelManagePage()
        case .channelRemark:
            enterChannelRemarkPage()
        case .channelMyAlias:
            enterChannelMyAliasPage()
        case .searchHistoty:
            enterChannelSearchHistoryPage()
        case .clearHistory:
            showClearHistorySheet()
        case .channelLeave:
            showLeaveChannelSheet()
        case .channelDelete:
            showDeleteChannelSheet()
        case .report:
            showReportSheet()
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

extension ChannelChatDetailViewController: ChatDetailCellDelegate {
    func didTapMember(pubkey: String) {
        ContactServiceInstance()?.pushContactProfile(with: pubkey)
    }

    func didTapAddMember() {
        enterChannelAddMemberPage()
    }

    func didTapRemoveMember() {
        enterChannelRemoveMemberPage()
    }

    func didChangeMute(enabled: Bool) {
        muteAction(isMute: enabled)
    }

    func didChangeSticky(enabled: Bool) {
        stickyAction(isSticky: enabled)
    }

    func didChangeSaveToContacts(enabled: Bool) {
        saveToContactsAction(enable: enabled)
    }

    func didChangeOnScreenNames(enabled: Bool) {
        onScreenNamesAction(enable: enabled)
    }
}
