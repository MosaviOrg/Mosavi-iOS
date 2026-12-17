//
//  MessageModelDelegate.swift
//  MOSS
//

import Foundation

protocol MessageModelDelegate: AnyObject {
    /// Called when the model is sent successfully.
    func modelDidSend(model: MessageModel)

    /// Called when the model is updated.
    func modelDidUpdated(model: MessageModel)

    func modelDidReedit(model: MessageRecallModel)
}
