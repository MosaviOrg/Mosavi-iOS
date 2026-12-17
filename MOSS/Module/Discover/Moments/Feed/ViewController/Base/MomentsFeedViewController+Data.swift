//
//  MomentsFeedViewController+Data.swift
//  MOSS
//

import MossKit

extension MomentsFeedViewController {

    func fetchPrivacySettings() {
        Task { @MainActor in
            guard let pubkey = momentsPubkey else {
                return
            }
            let result = await momentsService?.fetchPrivacySettings(pubkey: pubkey)
            if result == true {
                reloadHeaderCell()
            }
        }
    }

    func initData() {
        Task { @MainActor in
            await manager?.initList()
            reloadData()
        }
    }

    // MARK: - Pull to Refresh

    func refreshData(delayReturn: Bool = false) {
        MMILog("MomentsFeed begin refreshData")
        Task { @MainActor in
            let count = await manager?.refreshList()
            if delayReturn {
                // On a user-initiated pull refresh, delay ending the refresh by 1s to avoid refreshing too fast
                do {
                    try await Task.sleep(nanoseconds: 1_000_000_000)
                } catch {
                    // When the delay is cancelled, end the task, keeping the existing behavior of not updating the UI.
                    return
                }
            }
            refreshView.endRefreshing()
            // After a refresh is triggered, the footer must be reset
            // Otherwise, with footer = nil, scroll loading cannot be triggered after the page refreshes again
            enableFooterLoadMore(enable: true)
            if count != nil {
                // API returned successfully; refresh the list
                reloadData()
            }
        }
    }

    // MARK: - Footer Load More

    /// Automatically loads more data when the user scrolls to the bottom
    @objc func beginFooterLoadMore() {
        MMILog("MomentsFeed begin load more")
        Task {
            let count = await manager?.loadMore()
            if let count {
                // API returned successfully
                if count == 0 {
                    // No more data
                    endFooterLoadMore(hasMore: false)
                } else {
                    endFooterLoadMore()
                    reloadData()
                }
            } else {
                // API error
                endFooterLoadMore()
            }
        }
    }

    /// Allow scroll loading of more
    func enableFooterLoadMore(enable: Bool) {
        if enable {
            tableView.mj_footer = loadFooter
            tableView.mj_footer?.endRefreshing()
        } else {
            tableView.mj_footer?.endRefreshing()
            tableView.mj_footer = nil
        }
    }

    /// End scroll loading
    func endFooterLoadMore(hasMore: Bool = true) {
        if hasMore {
            tableView.mj_footer?.endRefreshing()
        } else {
            tableView.mj_footer?.endRefreshingWithNoMoreData()
        }
    }
}
