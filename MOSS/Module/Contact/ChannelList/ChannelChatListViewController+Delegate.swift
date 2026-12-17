//
//  ChannelChatListViewController+Delegate.swift
//  MOSS
//

import MossClientUI
import Foundation
import UIKit

extension ChannelChatListViewController: ContactServicePresentResult {
    func refreshContact() {
        reloadData()
        resultView?.search(text: searchBar.text)
    }
}

extension ChannelChatListViewController: MossSearchBarDelegate {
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

extension ChannelChatListViewController: UITableViewDataSource, UITableViewDelegate {

    var channelCellType: ChannelChatListCellType {
        switch config.enterFrom {
        case .contactTab:
            return .channel
        case .forward:
            return .multiChannel
        }
    }

    var cellTypes: [ChannelChatListCellType] {
        var result = [ChannelChatListCellType]()
        result.append(.search)
        let count = channelEntities.count
        result.append(contentsOf: Array(repeating: channelCellType, count: count))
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
        if let channelCell = cell as? ChannelChatListChannelCell {
            let entity = channelEntities.value(of: indexPath.row - 1)
            channelCell.channelEntity = entity
            channelCell.isLastCell = indexPath.row == channelEntities.count
        } else if let countCell = cell as? ChannelChatListCountCell {
            countCell.count = channelEntities.count
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cellType = cellTypes[indexPath.row]
        switch cellType {
        case .search:
            beginSearch()
        case .channel:
            didSelectChannel(indexPath: indexPath)
        case .multiChannel:
            didSelectMultiChannel(indexPath: indexPath)
        case .count:
            break
        }
    }

    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        guard hideNavigationBar == false else { return }
        let offsetY = scrollView.contentOffset.y
        let halfSearch = ChannelChatListBaseUI.SearchCellHeight / 2.0
        if offsetY < halfSearch {
            scrollView.setContentOffset(.init(x: 0, y: 0), animated: true)
        } else if offsetY >= halfSearch && offsetY < ChannelChatListBaseUI.SearchCellHeight {
            scrollView.setContentOffset(.init(x: 0, y: ChannelChatListBaseUI.SearchCellHeight), animated: true)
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
