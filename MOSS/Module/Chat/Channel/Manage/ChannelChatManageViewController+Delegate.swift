//
//  ChannelChatManageViewController+Delegate.swift
//  MOSS
//

import MossClientUI
import Foundation

extension ChannelChatManageViewController: UITableViewDataSource, UITableViewDelegate {

    var cellData: [ChatDetailCellType] {
        var result = [ChatDetailCellType]()
        result.append(contentsOf: [.channelPublicSearch, .block])
        // Only the channel owner can transfer ownership
        if selfMemberEntity.role == .owner {
            result.append(.channelTransfer)
        }
        result.append(contentsOf: [.channelAdmin, .block])
        result.append(contentsOf: [.channelAllMute, .channelBlock, .block])
        if selfMemberEntity.role == .owner {
            result.append(.channelDisband)
        }
        return result
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return cellData.count
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let cellType = cellData[indexPath.row]
        return cellType.cellHeight
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cellType = cellData[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)
        if var detailCell = cell as? ChatDetailCellProtocol {
            detailCell.delegate = self
            detailCell.cellType = cellType
            detailCell.updateChannel(channelEntity: channelEntity)
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cellType = cellData[indexPath.row]
        switch cellType {
        case .channelTransfer:
            enterChannelTransferPage()
        case .channelAdmin:
            enterChannelAdminPage()
        case .channelBlock:
            enterChannelBlockPage()
        case .channelDisband:
            showChannelDisbandSheet()
        default:
            break
        }
    }
}

extension ChannelChatManageViewController: ChatDetailCellDelegate {
    func didChangeChannelPublicSearch(enabled: Bool) {
        changeChannelPublicSearch(enabled: enabled)
    }

    func didChangeChannelAllMute(enabled: Bool) {
        changeChannelAllMute(enabled: enabled)
    }
}
