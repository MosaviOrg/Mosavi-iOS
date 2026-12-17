//
//  ChatMessageView+Load.swift
//  MOSS
//

import Foundation
import MJRefresh

extension ChatMessageView {

    func refreshMessage() {
        ChatILog("ChatMessageView refreshMessage")
        dismissMenuView()
        tableView.reloadDataAndAdjustContentInset()
    }

    func endInit() {
        ChatILog("ChatMessageView endInit")
        tableView.reloadDataAndAdjustContentInset()
    }

    /// Triggers header or footer message preloading.
    func preLoadOrRefreshMore(indexPath: IndexPath) {
        guard tableView.isDragging || tableView.isDecelerating else {
            return
        }
        let dataCount = data.count
        guard dataCount > 0 else {
            return
        }
        // Pre load more
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            if tableView.mj_footer != nil, indexPath.row >= (dataCount - 1) {
                ChatILog("ChatMessageView preLoad More indexPath: \(indexPath)")
                tableView.mj_footer?.beginRefreshing()
            }
            // Pre refresh more
            if tableView.mj_header != nil, indexPath.row == 0 {
                ChatILog("ChatMessageView preRefresh More indexPath: \(indexPath)")
                tableView.mj_header?.beginRefreshing()
            }
        }
    }

    // MARK: - PullRefresh

    /// With the list inverted, triggers loading newer messages.
    @objc func beginHeaderPullRefresh() {
        ChatILog("ChatMessageView beginHeaderPullRefresh")
        delegate?.messageBeginPullRefresh()
    }

    /// With the list inverted, whether the load-newer component is enabled. Disabled by default; set to true when entering from history search.
    public func enableHeaderPullRefresh(enable: Bool) {
        ChatILog("ChatMessageView enableHeaderPullRefresh: \(enable)")
        if enable {
            tableView.mj_header = refreshHeader
        } else {
            tableView.mj_header?.endRefreshing()
            tableView.mj_header = nil
        }
    }

    /// With the list inverted, called after loading newer messages ends.
    /// Since the list head faces down, the list offset must be restored to its original position after newer messages are loaded.
    public func endHeaderPullRefresh(count: Int, hasMore: Bool) {
        ChatILog("ChatMessageView endHeaderPullRefresh count: \(count), hasMore: \(hasMore)")
        dismissMenuView()
        let oldContentHeight = tableView.contentSize.height
        let oldContentOffSetY = tableView.contentOffset.y
        if count > 0 {
            tableView.reloadData()
        }
        tableView.mj_header?.endRefreshing()
        if !hasMore {
            tableView.mj_header = nil
        }
        let newContentHeight = tableView.contentSize.height
        let newOffsetY = newContentHeight - oldContentHeight + oldContentOffSetY
        tableView.setContentOffset(.init(x: 0, y: newOffsetY), animated: false)
        let indexPath = IndexPath(row: count, section: 0)
        tableView.scrollToRow(at: indexPath, at: .top, animated: false)
    }

    // MARK: - LoadMore

    /// With the list inverted, triggers loading history messages.
    @objc func beginFooterLoadMore() {
        guard tableView.isDragging || tableView.isDecelerating else {
            tableView.mj_footer?.endRefreshing()
            return
        }
        ChatILog("ChatMessageView beginFooterLoadMore")
        delegate?.messageBeginLoadMore()
    }

    /// With the list inverted, whether loading history messages is enabled.
    public func enableFooterLoadMore(enable: Bool) {
        ChatILog("ChatMessageView enableFooterLoadMore: \(enable)")
        if enable {
            tableView.mj_footer = loadFooter
        } else {
            tableView.mj_footer?.endRefreshing()
            tableView.mj_footer = nil
        }
    }

    /// With the list inverted, called after loading history messages ends.
    public func endFooterLoadMore(count: Int, hasMore: Bool) {
        ChatILog("ChatMessageView endFooterLoadMore count: \(count), hasMore: \(hasMore)")
        dismissMenuView()
        if count > 0 {
            tableView.reloadData()
        }
        tableView.adjustContentInsetIfNeeded()
        tableView.mj_footer?.endRefreshing()
        if !hasMore {
            tableView.mj_footer = nil
        }
    }
}
