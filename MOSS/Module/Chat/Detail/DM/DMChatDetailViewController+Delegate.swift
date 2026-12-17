//
//  DMChatDetailViewController+Delegate.swift
//  MOSS
//

import MossClientUI
import Foundation

extension DMChatDetailViewController: UITableViewDataSource, UITableViewDelegate {

    var cellData: [ChatDetailCellType] {
        var result = [ChatDetailCellType]()
        result.append(.user)
        result.append(.block)
        result.append(.searchHistoty)
        result.append(.block)
        result.append(.burnAfterReadTTL)
        if let ttl = chatEntity?.metadata?.barTTL, ttl > 0 {
            result.append(.burnAfterReadTTLSubCell)
        }

        if !isSelf {
            result.append(.mute)
        }
        result.append(.sticky)
        result.append(contentsOf: [.block, .clearHistory])
        if !isSelf {
            result.append(contentsOf: [.block, .report])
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
            detailCell.updateChat(chatEntity: chatEntity)
            detailCell.updateUser(userEntity: userEntity)
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cellType = cellData[indexPath.row]
        switch cellType {
        case .searchHistoty:
            searchHistotyAction()
        case .clearHistory:
            clearHistotyAction()
        case .report:
            reportAction()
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

extension DMChatDetailViewController: ChatDetailCellDelegate {
    func didTapMember(pubkey: String) {
        userAvatarAction(userPubkey: pubkey)
    }

    func didTapAddMember() {
        userPlusAction()
    }

    func didChangeMute(enabled: Bool) {
        muteAction(isMute: enabled)
    }

    func didChangeSticky(enabled: Bool) {
        stickyAction(isSticky: enabled)
    }
}
