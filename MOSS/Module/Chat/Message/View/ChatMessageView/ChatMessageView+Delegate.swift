//
//  ChatMessageView+TableView.swift
//  MOSS
//

import Foundation

extension ChatMessageView: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return data.count
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if let model = data.value(of: indexPath.row) {
            return model.layoutModel.cellHeight
        }
        return 0.0
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if let model = data.value(of: indexPath.row) {
            let cell = tableView.dequeueReusableCell(withIdentifier: model.messageType.cellIdentifier,
                                                     for: indexPath)
            if let messageCell = cell as? ChatMessageBaseCell {
                messageCell.cellModel = model
                messageCell.delegate = self
            }
            return cell
        }
        return UITableViewCell()
    }

    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        if let messageCell = cell as? ChatMessageCellProtocol {
            messageCell.cellWillDisplay(indexPath: indexPath)
        }
        preLoadOrRefreshMore(indexPath: indexPath)
    }

    func tableView(_ tableView: UITableView, didEndDisplaying cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        if let messageCell = cell as? ChatMessageCellProtocol {
            messageCell.cellDidEndDisplaying(indexPath: indexPath)
        }
    }
}

extension ChatMessageView: UIScrollViewDelegate {
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        endMessageEditing()
    }

    static var workItemKey: Int8 = 0
    private var workItem: DispatchWorkItem? {
        get {
            return objc_getAssociatedObject(self, &Self.workItemKey) as? DispatchWorkItem
        }
        set {
            objc_setAssociatedObject(self, &Self.workItemKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        // Cancel any previous work item
        workItem?.cancel()

        // Create a new work item with a slight delay to throttle the update rate
        let workItem = DispatchWorkItem { [weak self] in
            guard let self = self else { return }
            if let topCell = self.getTopVisibleCell() {
                if let messageCell = topCell as? ChatMessageBaseCell,
                   let cellModel = messageCell.cellModel {
                    delegate?.messageViewDidChangedTopCell(topCellModel: cellModel)
                }
            }
        }

        // Schedule the work item to run after a slight delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1, execute: workItem)

        // Store the new work item
        self.workItem = workItem
    }

    func getTopVisibleCell() -> UITableViewCell? {
        guard let indexPaths = tableView.indexPathsForVisibleRows else {
            return nil
        }

        var topCell: UITableViewCell?
        var minimumVisibleY = CGFloat.greatestFiniteMagnitude

        for indexPath in indexPaths {
            let cellRect = tableView.rectForRow(at: indexPath)
            let convertedRect = tableView.convert(cellRect, to: tableView.superview)
            let visibleY = convertedRect.origin.y

            if visibleY < minimumVisibleY {
                minimumVisibleY = visibleY
                topCell = tableView.cellForRow(at: indexPath)
            }
        }

        return topCell
    }
}

extension ChatMessageView: ChatMessageCellDelegate {
    var messageView: ChatMessageView { self }

    func avatarButtonAction(model: MessageModel?) {
        if let model {
            delegate?.messageAvatarDidTapped(model: model)
        }
    }

    func avatarButtonLongAction(model: MessageModel?) {
        if let model {
            delegate?.messageAvatarDidLongPressed(model: model)
        }
    }

    func messageCellQuoteDidTapped(cell: ChatMessageBaseCell) {
        dismissMenuView()
        delegate?.messageCellQuoteDidTapped(cell: cell)
    }

    func retryButtonAction(cell: ChatMessageBaseCell) {
        delegate?.messageCellDidRetry(cell: cell)
    }

    func messageCellDidTapped(cell: ChatMessageBaseCell) {
        dismissMenuView()
        delegate?.messageCellDidTapped(cell: cell)
    }

    func messageCellDidDoubleTapped(cell: ChatMessageBaseCell) {
        dismissMenuView()
        delegate?.messageCellDidDoubleTapped(cell: cell)
    }

    func messageCellDidLongPressed(cell: ChatMessageBaseCell) {
        showMenuView(cell: cell)
        if let textCell = cell as? ChatMessageTextCell {
            textCell.textViewSelectAll()
        }
    }

    func textMessageDidSelect(cell: ChatMessageTextCell, selectRange: NSRange) {
        if selectRange.length > 0 {
            showMenuView(cell: cell, textSelectAll: false)
        } else {
            dismissMenuView()
        }
    }

    func textMessageDidSelectAll(cell: ChatMessageTextCell) {
        showMenuView(cell: cell)
    }

    func messageCellIsVisibleOnScreen(cell: ChatMessageBaseCell) -> Bool {
        let indexPath = tableView.indexPath(for: cell)
        let visibleIndexPaths = tableView.indexPathsForVisibleRows
        if let indexPath, let visibleIndexPaths, visibleIndexPaths.contains(indexPath) {
            return true
        }
        return false
    }

    func barMessageDidExpired(messageID: String) {
        delegate?.barMessageDidExpired(messageID: messageID)
    }

    func barMessageCountDownDidEnd(messageID: String) {
        delegate?.barMessageCountDownDidEnd(messageID: messageID)
    }

    func reeditMessage(model: MessageRecallModel) {
        delegate?.messageViewDidReedit(model: model)
    }
}
