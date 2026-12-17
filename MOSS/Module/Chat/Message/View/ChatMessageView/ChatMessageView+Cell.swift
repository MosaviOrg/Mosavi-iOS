//
//  ChatMessageView+Cell.swift
//  MOSS
//

extension ChatMessageView {
    func updateVisibleCells() {
        // Gets all visible cells.
        let visibleCells = tableView.visibleCells

        for cell in visibleCells {
            if let messageCell = cell as? ChatMessageBaseCell {
                messageCell.updateBARCountdown()
            }
        }
    }
}
