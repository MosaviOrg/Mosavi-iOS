//
//  ContactProfileViewController+Delegate.swift
//  MOSS
//

import MossClientUI
import Foundation

extension ContactProfileViewController: UITableViewDelegate, UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return cellData.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let cellType = cellData[indexPath.row]
        if cellType == .reply {
            if let applyEntity {
                let height = ContactProfileReplyCell.calculateCellHeight(
                    applyEntity: applyEntity,
                    userEntity: userEntity
                )
                return height
            }
        }
        return cellType.cellHeight
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cellType = cellData[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)
        if var profileCell = cell as? ContactProfileCellProtocol {
            profileCell.cellType = cellType
            if let userEntity {
                profileCell.updateUI(with: userEntity)
            }
            if let applyEntity {
                profileCell.updateUI(with: applyEntity)
            }
            if let userCell = profileCell as? ContactProfileUserCell {
                userCell.avatarClickBlock = { [weak self] image in
                    self?.enterProfileAvatarPage(avatarImage: image)
                }
            }
            if let momentsCell = profileCell as? ContactProfileMomentsCell {
                momentsCell.mediaItemList = momentsMediaItemList
            }
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cellType = cellData[indexPath.row]
        switch cellType {
        case .desc:
            enterAboutDetailPage()
        case .add:
            enterSendRequestPage()
        case .confirm:
            enterConfirmRequestPage()
        case .message:
            enterMessagePage()
        case .call:
            beginCall()
        case .moments:
            enterMomentsPage()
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
