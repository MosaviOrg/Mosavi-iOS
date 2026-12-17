//
//  GroupChatListViewController+Delegate.swift
//  MOSS
//

import MossClientUI
import Foundation
import MossKit

extension GroupChatListViewController: ContactServicePresentResult {
    func refreshContact() {
        reloadData()
        resultView?.search(text: searchBar.text)
    }
}

extension GroupChatListViewController: MossSearchBarDelegate {
    func searchBarCancelButtonClicked(_ searchBar: MossSearchBar) {
        resultView?.search(text: nil)
        endSearch()
    }

    func searchBar(_ searchBar: MossSearchBar, textDidChange searchText: String) {
        resultView?.search(text: searchBar.text)
    }

    func searchBarSearchButtonClicked(_ searchBar: MossSearchBar) {
        resultView?.search(text: searchBar.text)
        searchBar.resignFirstResponder()
    }
}

extension GroupChatListViewController: UITableViewDataSource, UITableViewDelegate {

    var groupCellType: GroupChatListCellType {
        switch config.enterFrom {
        case .contactTab:
            return .group
        case .forward:
            return .multiGroup
        }
    }

    var cellTypes: [GroupChatListCellType] {
        var result = [GroupChatListCellType]()
        result.append(.search)
        let count = groupEntities.count
        result.append(contentsOf: Array(repeating: groupCellType, count: count))
        if count > 0 {
            if config.enterFrom == .contactTab {
                result.append(.count)
            }
        } else {
            return []
        }
        return result
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return cellTypes.count
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let cellType = cellTypes[indexPath.row]
        return cellType.cellHeight
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cellType = cellTypes[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)
        if let groupCell = cell as? GroupChatListGroupCell {
            let entity = groupEntities.value(of: indexPath.row - 1)
            groupCell.groupEntity = entity
            groupCell.isLastUser = indexPath.row == groupEntities.count
        } else if let countCell = cell as? GroupChatListCountCell {
            countCell.count = groupEntities.count
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cellType = cellTypes[indexPath.row]
        switch cellType {
        case .search:
            beginSearch()
        case .group:
            didSelectGroup(indexPath: indexPath)
        case .multiGroup:
            didSelectMultiGroup(indexPath: indexPath)
        default:
            break
        }
    }

    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        let offsetY = scrollView.contentOffset.y
        let halfSearch = GroupChatListBaseUI.SearchCellHeight / 2.0
        if offsetY < halfSearch {
            scrollView.setContentOffset(.init(x: 0, y: 0), animated: true)
        } else if offsetY >= halfSearch && offsetY < GroupChatListBaseUI.SearchCellHeight {
            scrollView.setContentOffset(.init(x: 0, y: GroupChatListBaseUI.SearchCellHeight), animated: true)
        }
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        if offsetY < 0 {
            searchBackView.top = offsetY
            searchBackView.height = abs(offsetY)
        }
    }
}
