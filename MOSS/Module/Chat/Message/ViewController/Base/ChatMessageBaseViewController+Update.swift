//
//  ChatMessageBaseViewController+Update.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

extension ChatMessageBaseViewController {

    // MARK: - NavBar

    func updateUnreadButton(count: Int) {
        guard count > 0 else {
            unreadButton.isHidden = true
            updateNavigationItemViewSize()
            return
        }
        unreadButton.isHidden = false
        unreadButton.titleText = count > 999 ? "999+" : "\(count)"
        unreadButton.layoutIfNeeded()

        let titleWidth = unreadButton.titleLabel?.intrinsicContentSize.width ?? 0.0
        let buttonWidth = max(navigationButtonWH, ceil(titleWidth) + 8.0)
        unreadButton.snp.remakeConstraints { make in
            make.width.equalTo(buttonWidth).priority(.high)
            make.height.equalTo(navigationButtonWH).priority(.high)
        }
        updateNavigationItemViewSize()
    }

    // MARK: - ChatBar

    func updateChatBarHeight(textHeight: CGFloat) {
        chatBar.adjustChatBarHeight(textHeight: textHeight)
        chatBar.width = view.width
        chatBarBackView.height = chatBar.height + SAFE_AREA_INSETS.bottom
        chatBarBackView.width = view.width
    }

    func updateChatBarBottom() {
        if keyboardHeight > 0 {
            chatBar.bottom = view.bottom - keyboardHeight
        } else {
            chatBar.bottom = view.bottom - SAFE_AREA_INSETS.bottom
        }
        chatBarBackView.bottom = chatBar.bottom + SAFE_AREA_INSETS.bottom
    }

    // MARK: - MessageView

    @objc func updateMessageView(needsLayout: Bool = true) {
        guard let nx_navigationBar else {
            return
        }
        messageView.width = view.width
        messageView.height = chatBar.top - nx_navigationBar.bottom
        messageView.top = nx_navigationBar.bottom
        if needsLayout {
            messageView.setNeedsLayout()
            messageView.layoutIfNeeded()
        }
    }

    public func refreshData(afterDelay: Bool = false) {
        DispatchQueue.main.asyncAfter(deadline: .now() + (afterDelay ? 0.05 : 0)) {
            self.messageView.refreshMessage()
        }
    }

    public func initData() {
        messageView.endInit()
    }

    public func pullRefreshData(count: Int, hasMore: Bool) {
        messageView.endHeaderPullRefresh(count: count, hasMore: hasMore)
    }

    public func loadMoreData(count: Int, hasMore: Bool) {
        messageView.endFooterLoadMore(count: count, hasMore: hasMore)
    }

    public func scrollToCell(index: Int, afterDelay: Bool = false) {
        DispatchQueue.main.asyncAfter(deadline: .now() + (afterDelay ? 0.05 : 0)) {
            self.messageView.scrollToCell(index: index, animated: false)
        }
    }

    public func shouldScrollToBottom() -> Bool {
        let tableViewHeight = view.height - chatBar.height - (nx_navigationBar?.height ?? 0)
        let contentOffsetY = messageView.tableView.contentOffset.y
        // if messageView scrolll offset is over half of screen, DONOT auto scroll to last cell
        if contentOffsetY < (tableViewHeight / 2.0) {
            return true
        }
        return false
    }

    public func scrollToBottom(animated: Bool = false, afterDelay: Bool = false) {
        DispatchQueue.main.asyncAfter(deadline: .now() + (afterDelay ? 0.05 : 0)) {
            self.messageView.scrollToBottom(animated: animated)
        }
    }

    public func showMessageView(afterDelay: Bool = false) {
        DispatchQueue.main.asyncAfter(deadline: .now() + (afterDelay ? 0.1 : 0)) {
            self.messageView.isHidden = false
        }
    }

    public func enableMessagePullRefresh(enable: Bool) {
        DispatchQueue.asyncMain {
            self.messageView.enableHeaderPullRefresh(enable: enable)
        }
    }

    public func enableMessageLoadMore(enable: Bool) {
        DispatchQueue.asyncMain {
            self.messageView.enableFooterLoadMore(enable: enable)
        }
    }
}
