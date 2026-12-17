//
//  ChatMessageCellDelegate.swift
//  MOSS
//

import Foundation

protocol ChatMessageCellDelegate: AnyObject {

    var messageView: ChatMessageView { get }

    /// Avatar button
    func avatarButtonAction(model: MessageModel?)

    /// Avatar button long press action
    func avatarButtonLongAction(model: MessageModel?)

    /// Retry button
    func retryButtonAction(cell: ChatMessageBaseCell)

    /// Cell message tap
    func messageCellDidTapped(cell: ChatMessageBaseCell)

    /// Cell message double tap
    func messageCellDidDoubleTapped(cell: ChatMessageBaseCell)

    /// Cell message long press
    func messageCellDidLongPressed(cell: ChatMessageBaseCell)

    /// Cell quote message tap
    func messageCellQuoteDidTapped(cell: ChatMessageBaseCell)

    func textMessageDidSelect(cell: ChatMessageTextCell, selectRange: NSRange)

    func textMessageDidSelectAll(cell: ChatMessageTextCell)

    /// message cell is visible on screen
    func messageCellIsVisibleOnScreen(cell: ChatMessageBaseCell) -> Bool

    /// For bar message did expired
    func barMessageDidExpired(messageID: String)

    /// For bar message count down did end
    func barMessageCountDownDidEnd(messageID: String)

    /// message reedit action
    func reeditMessage(model: MessageRecallModel)
}

protocol ChatMessageCellProtocol {
    func cellWillDisplay(indexPath: IndexPath)
    func cellDidEndDisplaying(indexPath: IndexPath)
}

extension ChatMessageCellProtocol {
    func cellWillDisplay(indexPath: IndexPath) {}
    func cellDidEndDisplaying(indexPath: IndexPath) {}
}
