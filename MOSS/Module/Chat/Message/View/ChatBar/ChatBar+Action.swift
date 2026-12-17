//
//  ChatBar+Action.swift
//  MOSS
//

import MossClientUI
import Foundation
import MossKit

extension ChatBar {

    internal func beginVoiceInput() {
        stashAttributedTextIfNeeded()
        delegate?.statusWillChanged(from: status, to: .voice)
        textView.resignFirstResponder()
        status = .voice
        reloadTextView(forceUpdate: true)
        reloadQuote()
        updateButtonStatus()
    }

    internal func beginKeyboardInput() {
        restoreStagingAttributedTextIfNeeded()
        delegate?.statusWillChanged(from: status, to: .keyboard)
        textView.becomeFirstResponder()
        status = .keyboard
        reloadTextView(forceUpdate: true)
        reloadQuote()
        updateButtonStatus()
    }

    @objc internal func voiceButtonAction() {
        if status == .voice {
            beginKeyboardInput()
       } else {
            beginVoiceInput()
        }
    }

    @objc internal func moreButtonAction() {
        // Exit voice
        restoreStagingAttributedTextIfNeeded()
        if status == .more {
            // show keyboard
            delegate?.statusWillChanged(from: status, to: .keyboard)
            textView.becomeFirstResponder()
            status = .keyboard
        } else {
            // show more panel
            delegate?.statusWillChanged(from: status, to: .more)
            textView.resignFirstResponder()
            status = .more
        }
        reloadTextView(forceUpdate: true)
        reloadQuote()
        updateButtonStatus()
    }

    @objc internal func emojiButtonAction() {
        // Exit voice
        restoreStagingAttributedTextIfNeeded()
        if status == .emoji {
            // show keyboard
            delegate?.statusWillChanged(from: status, to: .keyboard)
            textView.becomeFirstResponder()
            status = .keyboard
        } else {
            // show emoji panel
            delegate?.statusWillChanged(from: status, to: .emoji)
            textView.resignFirstResponder()
            status = .emoji
        }
        reloadTextView(forceUpdate: true)
        reloadQuote()
        updateButtonStatus()
    }

    @objc internal func quoteCloseButtonAction() {
        quoteMessageModel = nil
        reloadTextView(forceUpdate: true)
        delegate?.chatBarDidCloseQuote()
    }

    // MARK: - Send

    func sendText() {
        guard let attributedText = textView.attributedText else {
            return
        }
        var mentionAll = false
        var mentionList: [String] = []
        attributedText.enumerateAttribute(
            .chatMentionPubkey,
            in: NSRange(location: 0, length: attributedText.length),
            options: []
        ) { value, _, _ in
            guard let pubkey = value as? String else {
                return
            }
            if pubkey == NSAttributedString.MentionAllPubkey {
                mentionAll = true
            } else {
                mentionList.append(pubkey)
            }
        }

        let text = attributedText.string
        let trimmedText = text.trimmed
        if trimmedText.isEmpty {
            MSAlert.showToast(from: self.navigationController(), title: "chat_single_content_blank_content".localized)
            clearTextView()
            return
        }
        // Remove trailing empty character
        let trimmedTrailingText = text.trimmingTrailing
        /* Check if the byte count of the message text is greater than the maximum allowed byte count */
        let data = trimmedTrailingText.data(using: .utf8)
        let byteCount = data?.count ?? 0
        let maxBytesOfMsgText = AppSettings.Chat.maxBytesOfMsgText
        if byteCount > maxBytesOfMsgText {
            alertMaxTextLength()
            ChatILog("Message text is too long: \(byteCount) bytes greater than \(maxBytesOfMsgText) ")
            return
        }
        do {
            let result = try delegate?.textViewWillSendText(text: trimmedTrailingText, originalAttributedString: attributedText, mentionAll: mentionAll, mentionList: mentionList)
            if result == true {
                quoteMessageModel = nil
                clearTextView(notifyChange: false)

                textView.isScrollEnabled = false
                textView.contentOffset = .zero
                delegate?.textViewDidSendSuccess()
                delegate?.textViewDidChanged(textData: nil)
            } else {
                ChatELog("Failed to send text message: result is false")
                MSAlert.showNetworkErrorToast()
            }
        } catch {
            ChatELog("Failed to send text message: \(error)")
            error.showApiErrorToast()
        }
    }

    /// Alert when text is too long
    private func alertMaxTextLength() {
        MSAlert.showSingleAlert(
            title: "msg_too_long_err_title".localized,
            actionTitle: "universal_ok_button".localized,
            handler: { [weak self] in
                self?.textView.becomeFirstResponder()
            }
        )
    }
}
