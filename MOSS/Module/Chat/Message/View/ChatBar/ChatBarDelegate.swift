//
//  ChatBarDelegate.swift
//  MOSS
//

import Foundation

protocol ChatBarDelegate: AnyObject {

    /// Status did changed
    /// - Parameters:
    ///   - from: old status
    ///   - to: new status
    func statusWillChanged(from fromStatus: ChatBarStatus, to toStatus: ChatBarStatus)

    /// Text View height change
    func textViewHeightDidChanged(height: CGFloat)

    /// Text view did changed, for draft
    func textViewDidChanged(textData: Data?)

    /// Text view requested to send current content.
    func textViewDidRequestSendText()

    /// Text View send text
    /// - Parameter text: String
    /// - Parameter originalAttributedString: original NSAttributedString of text
    /// - Returns: success or failed
    func textViewWillSendText(text: String, originalAttributedString: NSAttributedString, mentionAll: Bool, mentionList: [String]) throws -> Bool

    /// Text View send success
    func textViewDidSendSuccess()

    /// CharBar did close quote
    func chatBarDidCloseQuote()

    // MARK: Record
    func startRecording()

    func willCancelRecording(cancel: Bool)

    func didCancelRecording()

    func finishedRecording()

    // MARK: Group
    func didInvokedMention()
}
