//
//  ChatMessageViewDelegate.swift
//  MOSS
//

import Foundation

protocol ChatMessageViewDelegate: AnyObject {
    func messageData() -> [MessageModel]

    /// Called when need to pull more new messages.
    func messageBeginPullRefresh()

    /// Called when need to load more history messages.
    func messageBeginLoadMore()

    func messageViewEndEditing()

    func messageViewDidChangedTopCell(topCellModel: MessageModel)

    func messageAvatarDidTapped(model: MessageModel)

    func messageAvatarDidLongPressed(model: MessageModel)

    func messageCellDidTapped(cell: ChatMessageBaseCell)

    func messageCellDidDoubleTapped(cell: ChatMessageBaseCell)

    func messageCellQuoteDidTapped(cell: ChatMessageBaseCell)

    func messageCellDidRetry(cell: ChatMessageBaseCell)

    // MARK: Menu action
    func messageMenu(model: MessageModel, shouldShow type: MessageMenuType) -> Bool

    func messageMenu(model: MessageModel, didSelect type: MessageMenuType)

    // MARK: BAR message
    func barMessageDidExpired(messageID: String)

    func barMessageCountDownDidEnd(messageID: String)

    func messageViewDidReedit(model: MessageRecallModel)
}
