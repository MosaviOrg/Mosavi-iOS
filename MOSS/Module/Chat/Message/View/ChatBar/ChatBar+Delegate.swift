//
//  ChatBar+Delegate.swift
//  MOSS
//

import Foundation
import YYText

extension ChatBar: YYTextViewDelegate {
    func textViewShouldBeginEditing(_ textView: YYTextView) -> Bool {
        if status != .keyboard {
            self.delegate?.statusWillChanged(from: status, to: .keyboard)
            status = .keyboard
            updateButtonStatus()
        }
        return true
    }

    func textView(_ textView: YYTextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        if text == "@" {
            self.delegate?.didInvokedMention()
            return true
        }
        if text == "\n" {
            guard !currentAttributedText.string.trimmed.isEmpty else {
                return false
            }
            delegate?.textViewDidRequestSendText()
            return false
        }

        return true
    }

    func textViewDidChange(_ textView: YYTextView) {
        afterTextViewDidChange()
    }

    func textViewDidEndEditing(_ textView: YYTextView) {
        reloadTextView()
    }
}
