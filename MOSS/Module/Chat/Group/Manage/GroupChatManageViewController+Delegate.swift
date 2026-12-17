//
//  GroupChatManageViewController+Delegate.swift
//  MOSS
//

import MossClientUI
import Foundation

extension GroupChatManageViewController: UITableViewDataSource, UITableViewDelegate {

    var cellData: [ChatDetailCellType] {
        var result = [ChatDetailCellType]()
        result.append(contentsOf: [.groupRequiresReview, .block])
        result.append(contentsOf: [.groupJoinRequest, .block])
        // Only the owner can change the owner
        if selfMemberEntity.role == .owner {
            result.append(.groupChangeOwner)
        }
        result.append(contentsOf: [.groupAdmin, .block])
        // Only the owner can dissolve the group
        if selfMemberEntity.role == .owner {
            result.append(.groupDisband)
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
            detailCell.updateGroup(groupEntity: groupEntity)
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cellType = cellData[indexPath.row]
        switch cellType {
        case .groupJoinRequest:
            enterGroupJoinRequestPage()
        case .groupChangeOwner:
            presentChangeOwnerPage()
        case .groupAdmin:
            enterGroupAdminListPage()
        case .groupDisband:
            showGroupDisbandSheet()
        default:
            break
        }
    }
}

extension GroupChatManageViewController: ChatDetailCellDelegate {
    func groupRequiresReviewAction(enable: Bool) {
        changeGroupRequiresReview(enable: enable)
    }
}
