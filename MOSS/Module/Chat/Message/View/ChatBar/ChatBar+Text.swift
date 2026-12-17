//
//  ChatBar+Text.swift
//  MOSS
//

import Foundation
import MossKit
import SnapKit

extension ChatBar {

    // MARK: - Text Attributes

    var defaultAttributes: [NSAttributedString.Key: Any] {
        return [
            .foregroundColor: UIColor.textColorPrimary,
            .font: CHAT_TEXT_FONT
        ]
    }

    var defaultTypingAttributes: [String: Any] {
        return [
            NSAttributedString.Key.foregroundColor.rawValue: UIColor.textColorPrimary,
            NSAttributedString.Key.font.rawValue: CHAT_TEXT_FONT
        ]
    }

    var currentAttributedText: NSAttributedString {
        return textView.attributedText ?? NSAttributedString()
    }

    var textViewWidth: CGFloat {
        let iconOffset = ChatMessageBaseUI.ChatBar.iconOffset
        let iconWidth = ChatMessageBaseUI.ChatBar.iconWH
        // left is voice icon
        let leftPadding = iconWidth + iconOffset * 3.0
        // right is emoji + more icon
        let rightPadding = iconWidth * 2.0 + iconOffset * 4.0
        return SCREEN_WIDTH - leftPadding - rightPadding
    }

    // MARK: - Text Input

    func insertNewLineAtCursor() {
        guard !currentAttributedText.string.isEmpty else {
            return
        }
        insertTextAtCursor("\n")
    }

    /// Insert plain text at cursor position
    func insertTextAtCursor(_ string: String) {
        let attrString = NSAttributedString(string: string, attributes: defaultAttributes)
        insertTextAtCursor(attrString)
    }

    func insertTextAtCursor(_ attrString: NSAttributedString) {
        let mutableText = NSMutableAttributedString()
        if let currentText = textView.attributedText {
            mutableText.append(currentText)
        }
        let selectedRange = textView.selectedRange
        mutableText.replaceCharacters(in: selectedRange, with: attrString)
        let newCursorLocation = selectedRange.location + attrString.length
        setTextViewAttributedText(
            mutableText,
            selectedRange: NSRange(location: newCursorLocation, length: 0)
        )
    }

    /// Append attributed text to the back of textView.
    func appendText(_ attrString: NSAttributedString) {
        let mutableText = NSMutableAttributedString()
        if let currentText = textView.attributedText {
            mutableText.append(currentText)
        }
        mutableText.append(attrString)
        setTextViewAttributedText(
            mutableText,
            selectedRange: NSRange(location: mutableText.length, length: 0)
        )
    }

    func deleteBackward() {
        textView.deleteBackward()
    }

    func clearTextView(notifyChange: Bool = true) {
        setTextViewAttributedText(NSAttributedString(), notifyChange: notifyChange)
    }

    func setTextViewAttributedText(
        _ attributedText: NSAttributedString,
        selectedRange: NSRange? = nil,
        notifyChange: Bool = true
    ) {
        updateTextViewContent(notifyChange: notifyChange) {
            textView.attributedText = attributedText
            if let selectedRange {
                textView.selectedRange = selectedRange
            }
        }
    }

    private func updateTextViewContent(notifyChange: Bool, _ update: () -> Void) {
        if notifyChange {
            update()
            afterTextViewDidChange()
            return
        }

        // YYTextView also triggers shouldChangeTextIn when setting text / attributedText.
        // When a draft is silently restored to a lone "@", without temporarily removing the delegate it would be mistaken for user input of @ and pop up the mention list automatically.
        let textViewDelegate = textView.delegate
        textView.delegate = nil
        update()
        textView.delegate = textViewDelegate
    }

    // MARK: - Text State

    func afterTextViewDidChange() {
        textView.typingAttributes = defaultTypingAttributes

        reloadTextView()
        // Sync draft data
        let attributedText = currentAttributedText
        if attributedText.length > 0 {
            let attributedRepresentation = DraftTextRepresentation(attributedString: attributedText)
            if let data = try? JSONEncoder().encode(attributedRepresentation) {
                delegate?.textViewDidChanged(textData: data)
            }
        } else {
            // Clear draft data
            delegate?.textViewDidChanged(textData: nil)
        }
    }

    func reloadTextView(forceUpdate: Bool = false) {
        let textHeight = currentTextHeight()
        var viewHeight = max(textHeight, ChatMessageBaseUI.ChatBar.inputHeight)
        viewHeight = min(viewHeight, ChatMessageBaseUI.ChatBar.inputMaxHeight)
        textView.isScrollEnabled = textHeight > viewHeight
        let heightOffset = textHeight - viewHeight
        if viewHeight != textView.height || forceUpdate {
            delegate?.textViewHeightDidChanged(height: viewHeight)
        }
        if heightOffset > 0 {
            textView.setContentOffset(.init(x: 0, y: heightOffset), animated: true)
        }
    }

    func stashAttributedTextIfNeeded() {
        guard let attributedText = textView.attributedText,
              attributedText.length > 0 else {
            return
        }
        stagingAttributedText = attributedText.copy() as? NSAttributedString
        clearTextView(notifyChange: false)
    }

    func restoreStagingAttributedTextIfNeeded() {
        guard let attributedText = stagingAttributedText,
              attributedText.length > 0 else {
            return
        }
        setTextViewAttributedText(
            attributedText,
            selectedRange: NSRange(location: attributedText.length, length: 0),
            notifyChange: false
        )
        stagingAttributedText = nil
    }

    // MARK: - Quote

    func reloadQuote() {
        if showQuoteView {
            quoteView.quoteLabel.text = quoteMessageModel?.quoteText
            quoteView.isHidden = false
        } else {
            quoteView.quoteLabel.text = nil
            quoteView.isHidden = true
        }
        textView.snp.remakeConstraints { make in
            make.top.equalToSuperview().offset(ChatMessageBaseUI.ChatBar.inputTBOffset)
            make.left.equalTo(voiceButton.snp.right).offset(ChatMessageBaseUI.ChatBar.iconOffset)
            make.right.equalTo(emojiButton.snp.left).offset(-ChatMessageBaseUI.ChatBar.iconOffset)
            if showQuoteView {
                make.bottom.equalTo(quoteView.snp.top).offset(-ChatMessageBaseUI.ChatBar.inputTBOffset)
            } else {
                make.bottom.equalToSuperview().offset(-ChatMessageBaseUI.ChatBar.inputTBOffset)
            }
        }
    }
}
