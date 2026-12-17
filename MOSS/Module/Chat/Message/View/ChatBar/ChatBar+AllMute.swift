//
//  ChatBar+AllMute.swift
//  MOSS
//

extension ChatBar {
    func applyAllMutedStatus() {
        if isAllMuted {
            restoreStagingAttributedTextIfNeeded()
            textView.resignFirstResponder()
            delegate?.statusWillChanged(from: status, to: .none)
            status = .none
            quoteMessageModel = nil
            contentView.isUserInteractionEnabled = false
            contentView.alpha = 0.35
            allMutedHintView.isHidden = false
            delegate?.textViewHeightDidChanged(height: ChatMessageBaseUI.ChatBar.inputHeight)
        } else {
            contentView.isUserInteractionEnabled = true
            contentView.alpha = 1.0
            allMutedHintView.isHidden = true
            updateButtonStatus()
            reloadQuote()
            reloadTextView(forceUpdate: true)
        }
    }
}
