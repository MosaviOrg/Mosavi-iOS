//
//  ChatMessageView+Scroll.swift
//  MOSS
//

extension ChatMessageView {

    public func scrollToCell(index: Int, animated: Bool) {
        let count = self.data.count
        ChatILog("ChatMessageView scrollToCell index: \(index), data count: \(count)")
        guard index < count else {
            return
        }
        if index <= 2 {
            scrollToBottom(animated: animated)
            return
        }
        if index >= count - 2 {
            scrollToTop(animated: animated)
            return
        }
        dismissMenuView()
        let indexPath = IndexPath(row: index, section: 0)
        // Sometimes not available if only scroll to middle
        tableView.scrollToRow(at: indexPath, at: .none, animated: animated)
        tableView.scrollToRow(at: indexPath, at: .middle, animated: animated)
    }

    /// Scrolls to the top of the screen, i.e. the bottom of the list.
    public func scrollToTop(animated: Bool) {
        dismissMenuView()
        let rowCount = tableView.numberOfRows(inSection: 0)
        let count = min(self.data.count, rowCount)
        if count > 0 {
            let lastIndex = IndexPath(row: count - 1, section: 0)
//            ChatILog("ChatMessageView scrollToTop lastIndex: \(lastIndex)")
            // Sometimes not scroll correctly if only scroll to row once
            tableView.scrollToRow(at: lastIndex, at: .none, animated: animated)
            tableView.scrollToRow(at: lastIndex, at: .bottom, animated: animated)
        } else {
            ChatILog("ChatMessageView scrollToTop but no data")
        }
    }

    /// Scrolls to the bottom of the screen, i.e. the top of the list.
    public func scrollToBottom(animated: Bool) {
        dismissMenuView()
        let rowCount = tableView.numberOfRows(inSection: 0)
        let count = min(self.data.count, rowCount)
        if count > 0 {
            let firstIndex = IndexPath(row: 0, section: 0)
//            ChatILog("\(Self.self) scrollToBottom firstIndex: \(firstIndex)")
            // Sometimes not scroll correctly if only scroll to row once
            tableView.scrollToRow(at: firstIndex, at: .none, animated: animated)
            tableView.scrollToRow(at: firstIndex, at: .top, animated: animated)
        } else {
            ChatILog("ChatMessageView scrollToBottom but no data")
        }
    }
}
