//
//  ChatMemberSearchView+Delegate.swift
//  MOSS
//

import Foundation

extension ChatMemberSearchView: UITableViewDataSource, UITableViewDelegate {
    var showEmptyCell: Bool {
        guard searchText != nil else {
            return false
        }
        return searchModels.count == 0
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if showEmptyCell {
            return 1
        }
        return searchModels.count
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if showEmptyCell {
            return ChatBaseUI.Member.SearchEmptyCellHeight
        }
        return ChatBaseUI.Member.UserCellHeight
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if showEmptyCell {
            let cellType = ChatMemberListCellType.searchEmpty
            return tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)
        }
        let cellType = ChatMemberListCellType.user
        let cell = tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)
        if let userCell = cell as? ChatMemberListUserCell {
            let model = searchModels.value(of: indexPath.row)
            userCell.searchModel = model
            switch config.mode {
            case .contact, .groupCall, .groupAdmin, .channelAdmin, .channelBlockAdd, .channelBlockRemove:
                userCell.layoutStyle = .selectable
            case .groupRemove, .channelRemove:
                userCell.layoutStyle = .removable
            case .groupMemberList, .channelMemberList, .channelNonHidden, .channelBlockList:
                userCell.layoutStyle = .readonly
            }
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if showEmptyCell {
            return
        }
        guard let cell = tableView.cellForRow(at: indexPath),
              let userCell = cell as? ChatMemberListUserCell,
              let searchModel = userCell.searchModel else {
            return
        }
        if searchModel.multiSelectState == .unselect {
            guard delegate?.shouldSelectSearchModel(pubkey: searchModel.chatID) != false else {
                return
            }
            delegate?.searchDidSelected(model: searchModel)
        } else if searchModel.multiSelectState == .select {
            delegate?.searchDidUnselected(pubkey: searchModel.chatID)
        }
        userCell.didSelectedCell()
    }
}
