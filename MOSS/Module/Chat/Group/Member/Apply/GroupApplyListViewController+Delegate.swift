//
//  GroupApplyListViewController+Delegate.swift
//  MOSS
//

import MossClientUI
import Foundation

extension GroupApplyListViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.applyData.count
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let cellType: ChatMemberListCellType = .user
        return cellType.cellHeight
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cellType: ChatMemberListCellType = .user
        let cell = tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)
        if let userCell = cell as? ChatMemberListUserCell {
            userCell.model = viewModel.applyData.value(of: indexPath.row)
            userCell.layoutStyle = .removable
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cell = tableView.cellForRow(at: indexPath)
        if let userCell = cell as? ChatMemberListUserCell {
            if let model = userCell.model {
                switch model.state {
                case .disable, .disabledUnselected:
                    break
                case .unselect:
                    bottomView.addModel(model: model)
                case .select:
                    bottomView.removeModel(model: model)
                }
            }
            userCell.didSelectedCell()
        }
    }
}

extension GroupApplyListViewController: ChatSelectBottomViewDelegate {
    func didUnselectedMember(model: ChatSelectBottomItem) {
        changeApplyState(pubkey: model.bottomChatId, isSelected: false)
    }
    
    func didClickedDoneButton() {
        finishApplyMember()
    }
}
