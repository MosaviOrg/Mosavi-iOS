//
//  MomentsPostInputBar+Delegate.swift
//  MOSS
//

import MossClientUI

extension MomentsPostInputBar: UITextViewDelegate {
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        if text == "\n" {
            sendText()
            return false
        }

        return true
    }

    func textViewDidChange(_ textView: UITextView) {
        afterTextViewDidChange()
    }
}

extension MomentsPostInputBar {
    func sendText() {
        let text = textView.text ?? ""
        let trimmedText = text.trimmed
        if trimmedText.isEmpty {
            MSAlert.showToast(title: "chat_single_content_blank_content".localized)
            textView.text = nil
            afterTextViewDidChange()
            return
        }
        // Remove trailing empty character
        let trimmedTrailingText = text.trimmingTrailing
        /* Check if the byte count of the message text is greater than the maximum allowed byte count */
        let data = trimmedTrailingText.data(using: .utf8)
        let byteCount = data?.count ?? 0
        let maxBytesOfText = AppSettings.Moments.maxBytesOfCommentText
        if byteCount > maxBytesOfText {
            MSAlert.showToast(title: "moments_feed_post_comment_too_long_toast".localized)
            MMILog("MomentsPostInputBar sendText text byteCount:\(byteCount) > maxBytesOfText:\(maxBytesOfText)")
            return
        }
        // Prevent duplicate sends
        if isSending {
            return
        }
        isSending = true

        Task { @MainActor in
            let result = await delegate?.inputBar(self, willSendText: trimmedTrailingText)
            if result == true {
                postInfo = nil
                textView.text = nil
                afterTextViewDidChange()
                delegate?.inputBarDidSendTextSuccess(self)
            }
            isSending = false
        }
    }

    func afterTextViewDidChange() {
        reloadTextView()
        delegate?.inputBar(self, didChangeText: textView.text)
    }

    func reloadTextView() {
        let textViewWidth = textView.width
        let textHeight = ceil(textView.sizeThatFits(.init(width: textViewWidth, height: .greatestFiniteMagnitude)).height)
        var viewHeight = max(textHeight, MomentsPostBaseUI.Input.minInputHeight)
        viewHeight = min(viewHeight, MomentsPostBaseUI.Input.maxInputHeight)
        textView.isScrollEnabled = textHeight > viewHeight
        let heightOffset = textHeight - viewHeight
        if viewHeight != textView.height {
            delegate?.inputBar(self, didChangeHeight: viewHeight)
        }
        if heightOffset > 0 {
            textView.setContentOffset(.init(x: 0, y: heightOffset), animated: true)
        }
    }
}
