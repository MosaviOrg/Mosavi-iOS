//
//  ChatMessageBaseCell+Delegate.swift
//  MOSS
//

import Foundation

extension ChatMessageBaseCell: MessageModelDelegate {
    func modelDidSend(model: MessageModel) {
        guard model.messageID == cellModel?.messageID else {
            return
        }
        updateBARCountdown()
    }

    func modelDidUpdated(model: MessageModel) {
        guard model.messageID == cellModel?.messageID else {
            return
        }
        cellModel = model
    }

    func modelDidReedit(model: MessageRecallModel) {
        guard model.messageID == cellModel?.messageID else {
            return 
        }
        delegate?.reeditMessage(model: model)
    }
}
