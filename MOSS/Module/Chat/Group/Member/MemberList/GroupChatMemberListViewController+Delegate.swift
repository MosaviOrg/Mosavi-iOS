//
//  GroupChatMemberListViewController+Delegate.swift
//  MOSS
//

import MossClientUI
import Foundation
import MossKit

extension GroupChatMemberListViewController: ChatMemberSearchViewDelegate {
    func getSearchModelState(pubkey: String) -> ChatMemberSearchState {
        return .unselect
    }

    func searchDidCanceled() {
        endSearch()
    }

    func searchDidSelected(model searchModel: SearchUserModel) {
        ContactServiceInstance()?.pushContactProfile(with: searchModel.chatID)
    }
}

extension GroupChatMemberListViewController: MossSearchBarDelegate {
    func searchBarCancelButtonClicked(_ searchBar: MossSearchBar) {
        searchView.clearSearch()
        endSearch()
    }

    func searchBar(_ searchBar: MossSearchBar, textDidChange searchText: String) {
        let text = searchBar.text
        if isEmptyString(text) {
            searchView.clearSearch()
        } else {
            searchView.beginSearch(text: text)
        }
    }

    func searchBarSearchButtonClicked(_ searchBar: MossSearchBar) {
        searchView.beginSearch(text: searchBar.text)
    }
}

extension GroupChatMemberListViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UICollectionViewDelegate {

    var searchCell: GroupChatMemberListCellType {
        return GroupChatMemberListCellType.search
    }

    var cellTypes: [GroupChatMemberListCellType] {
        var result: [GroupChatMemberListCellType] = Array(repeating: .user, count: memberPubkeyList?.count ?? 0)
        if selfMemberEntity?.role == .member {
            if groupEntity?.requireReview == true {
                result.append(.share)
            } else {
                result.append(.add)
            }
        } else {
            // Owner and admins can remove members
            result.append(contentsOf: [.add, .remove])
        }
        return result
    }

    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 2
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if section == 0 {
            return 1
        }
        return cellTypes.count
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if indexPath.section == 0 {
            return .init(width: searchCell.cellWidth, height: searchCell.cellHeight)
        }
        let cellType = cellTypes[indexPath.row]
        return .init(width: cellType.cellWidth, height: cellType.cellHeight)
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        if section == 0 {
            return .zero
        }
        let tbPadding = ChatBaseUI.Member.ListTBPadding
        let lrPadding = ChatBaseUI.Member.ListLRPadding + ChatBaseUI.Member.ListUserOffset
        return .init(top: tbPadding, left: lrPadding, bottom: tbPadding, right: lrPadding)
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        if section == 0 {
            return 0.0
        }
        let lrPadding = ChatBaseUI.Member.ListLRPadding + ChatBaseUI.Member.ListUserOffset
        let itemLRPadding = lrPadding * 2.0
        let totalItemWidth: CGFloat = ChatBaseUI.Member.ListUserWidth * 5
        let totalSpacingWidth = collectionView.width - totalItemWidth - itemLRPadding
        let spacing = totalSpacingWidth / 4
        return spacing
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        if section == 0 {
            return ChatBaseUI.Member.ListUserOffset / 2.0
        }
        return ChatBaseUI.Member.ListUserOffset
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if indexPath.section == 0 {
            return collectionView.dequeueReusableCell(withReuseIdentifier: searchCell.cellIdentifier, for: indexPath)
        }
        let cellType = cellTypes[indexPath.row]
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: cellType.cellIdentifier, for: indexPath)
        if let functionCell = cell as? GroupChatMemberListFunctionCell {
            functionCell.cellType = cellType
        } else if let userCell = cell as? GroupChatMemberListUserCell {
            let userPubkey = memberPubkeyList?.value(of: indexPath.row)
            userCell.update(groupId: groupId, userPubkey: userPubkey)
        }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if indexPath.section == 0 {
            beginSearch()
            return
        }
        let cell = collectionView.cellForItem(at: indexPath)
        if let functionCell = cell as? GroupChatMemberListFunctionCell {
            switch functionCell.cellType {
            case .add:
                addMember()
            case .remove:
                removeMember()
            case .share:
                shareGroup()
            default:
                break
            }
        } else if let userCell = cell as? GroupChatMemberListUserCell {
            enterMemberPage(pubkey: userCell.userPubkey)
        }
    }
}
