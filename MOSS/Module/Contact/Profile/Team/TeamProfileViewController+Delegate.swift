//
//  TeamProfileViewController+Delegate.swift
//  MOSS
//

import MossClientUI

extension TeamProfileViewController: UITableViewDataSource, UITableViewDelegate {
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
        if var teamCell = cell as? TeamProfileCellProtocol {
            teamCell.cellType = cellType
            teamCell.updateUI(with: teamEntity)
            if let infoCell = teamCell as? TeamProfileInfoCell {
                infoCell.avatarClickBlock = { [weak self] image in
                    self?.enterProfileAvatarPage(avatarImage: image)
                }
            }
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cellType = cellData[indexPath.row]
        switch cellType {
        case .message:
            enterMessagePage()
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
