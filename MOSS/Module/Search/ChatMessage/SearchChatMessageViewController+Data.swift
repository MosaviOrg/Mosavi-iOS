//
//  SearchChatMessageViewController+Data.swift
//  MOSS
//

import MossKit
import MJRefresh

extension SearchChatMessageViewController {
    static var isLoadingKey: UInt8 = 0
    var isLoading: Bool {
        get {
            let value = objc_getAssociatedObject(self, &Self.isLoadingKey)
            return value as? Bool ?? false
        }
        set {
            objc_setAssociatedObject(self, &Self.isLoadingKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    func reloadData() {
        buildCellData()
        tableView.reloadData()
    }

    func enableLoadMore(enable: Bool) {
        if enable {
            tableView.mj_footer = refreshFooter
        } else {
            tableView.mj_footer?.endRefreshing()
            tableView.mj_footer = nil
        }
    }

    @objc func beginFooterLoadMore() {
        guard let searchText else {
            return
        }
        guard isLoading == false else {
            return
        }
        isLoading = true
        let offset = models.count
        manager.searchInChat(
            chatId: config.chatID,
            text: searchText,
            limit: searchLimit,
            offset: offset,
            completion: { [weak self] msgModels in
                guard let self else { return }
                models.append(contentsOf: msgModels)
                reloadData()
                tableView.mj_footer?.endRefreshing()
                if msgModels.count < searchLimit {
                    enableLoadMore(enable: false)
                }
                isLoading = false
            })
    }

    private func buildCellData() {
        var result = [SearchResultCellType]()
        defer {
            self.data = result
        }
        if config.pageFrom == .search {
            result.append(contentsOf: [.block, .chatInfo])
        }
        if isEmptyString(searchText) {
            return
        }
        if models.count <= 0 {
            result.append(contentsOf: [.block, .empty])
            return
        }
        if config.pageFrom == .search {
            result.append(contentsOf: [.block, .messageTitle])
        }
        numberOfHeaderCell = result.count
        result.append(contentsOf: Array(repeating: SearchResultCellType.message, count: models.count))
    }
}
