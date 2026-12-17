//
//  ChatMessageTopView+Delegate.swift
//  MOSS
//

import MossKit

extension ChatMessageTopView: UITableViewDataSource, UITableViewDelegate {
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
        if let titleCell = cell as? ChatMessageTopTitleCell {
            titleCell.cellType = cellType
            titleCell.requestCount = requestCount
            titleCell.notice = notificationText
        }
        if let callCell = cell as? ChatMessageTopGroupCallCell {
            callCell.cellType = cellType
            callCell.memberPubkeys = callingMembers
            callCell.joinGroupAction = { [weak self] in
                self?.delegate?.groupCallJoinAction?()
            }
        }

        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cellType = cellData[indexPath.row]
        didSelect(cellType: cellType)
    }
}
