//
//  ChatMessageTextView.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit
import MossKit

private let chatMessageLinkAttribute = NSAttributedString.Key("ChatMessageTextView.link")

class ChatMessageTextView: BaseView {

    typealias TextViewDidSelectAllBlock = () -> Void
    typealias TextviewDidSelectRangeBlock = (NSRange) -> Void
    typealias TextViewDoubleTapActionBlock = () -> Void
    /// Bool means click show more button or not
    typealias TextViewTapActionBlock = (Bool) -> Void
    var selectRangeBlock: TextviewDidSelectRangeBlock?
    var selectAllBlock: TextViewDidSelectAllBlock?
    var doubleTapAction: TextViewDoubleTapActionBlock?
    var tapAction: TextViewTapActionBlock?

    var attrText: AttributedString?

    var text: String?

    /// Text may folded, and show more button
    var moreTextRange: NSRange?

    var textColor: UIColor = .black90 {
        didSet {
            textView.textColor = textColor
        }
    }

    // MARK: - Observer
    private func addObservers() {
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow(notification:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(notification:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    }

    private func removeObserver() {
        // swiftlint:disable:next notification_center_detachment
        NotificationCenter.default.removeObserver(self)
    }

    @objc internal func keyboardWillShow(notification: Notification) {
        /// While the keyboard is up, ChatBar is the first responder.
        /// Selecting in the textView forces the system to exit ChatBar edit state, which dismisses the keyboard.
        /// So disabling textView selection while the keyboard is up avoids this problem.
        textView.isSelectable = false
    }

    @objc internal func keyboardWillHide(notification: Notification) {
        textView.isSelectable = true
    }

    // MARK: - Public

    public func prepareForReuse() {
        attrText = nil
        text = nil
        textView.attributedText = nil
        textView.text = nil
        removeObserver()
    }

    public func updateText() {
        if let attrText {
            textView.attributedText = displayAttributedText(from: NSAttributedString(attrText))
        } else if let text {
            textView.text = text
        } else {
            textView.attributedText = nil
            textView.text = nil
        }
        addObservers()
    }

    public func textViewUnselectAll() {
        textView.selectedRange = .init(location: NSNotFound, length: 0)
        oldSelectedRange = textView.selectedRange
    }

    public func textViewSelectAll() {
        textView.selectAll(nil)
        oldSelectedRange = textView.selectedRange
    }

    // MARK: - UI

    override func setupSubviews() {
        addSubview(textView)
    }

    override func buildConstraints() {
        textView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    var oldSelectedRange: NSRange = NSRange(location: NSNotFound, length: 0)
    lazy var textView: MessageTextView = {
        let textView = MessageTextView()
        textView.backgroundColor = .clear
        textView.textContainerInset = .zero
        textView.textColor = textColor
        textView.font = CHAT_TEXT_FONT
        textView.isEditable = false
        textView.isSelectable = true
        textView.isScrollEnabled = false
        textView.kbMoving.enable = false
        textView.delegate = self
        textView.tintColor = .friend3
        textView.textDragInteraction?.isEnabled = false
        textView.doubleTapGestureAction = { [weak self] in
            self?.doubleTapAction?()
        }
        textView.tapGestureAction = { [weak self] range in
            guard let self else { return }
            // change NSTextRange to NSRange
            if let range {
                let location = textView.offset(from: textView.beginningOfDocument, to: range.start)
                if let moreTextRange, NSLocationInRange(location, moreTextRange) {
                    tapAction?(true)
                    return
                }
                if let url = linkURL(at: location) {
                    chatService?.handleShareLinkTap(url: url)
                    return
                }
            }
            tapAction?(false)
        }
        return textView
    }()
}

extension ChatMessageTextView: UITextViewDelegate {
//    func textViewDidChangeSelection(_ textView: UITextView) {
//        let selectedRange = textView.selectedRange
//        let fullRange = NSRange(location: 0, length: textView.attributedText.length)
//        if fullRange.length <= 0 {
//            return
//        }
//        // oldSelectedRange is 0, default select full range
//        if oldSelectedRange.length == 0 || selectedRange.length >= fullRange.length {
//            oldSelectedRange = fullRange
//            selectAllBlock?()
//        } else {
//            oldSelectedRange = selectedRange
//            selectRangeBlock?(selectedRange)
//        }
//    }

    func textView(_ textView: UITextView, editMenuForTextIn range: NSRange, suggestedActions: [UIMenuElement]) -> UIMenu? {
        let fullRange = NSRange(location: 0, length: textView.attributedText.length)
        // oldSelectedRange is 0, default select full range
        if oldSelectedRange.length == 0 || range.length >= fullRange.length {
            textView.selectAll(nil)
            oldSelectedRange = fullRange
            selectAllBlock?()
            return UIMenu(children: [])
        } else {
            oldSelectedRange = range
            selectRangeBlock?(range)
            return UIMenu(children: [])
        }
    }
}

private extension ChatMessageTextView {
    func displayAttributedText(from attributedText: NSAttributedString) -> NSAttributedString {
        let displayText = NSMutableAttributedString(attributedString: attributedText)
        let fullRange = NSRange(location: 0, length: attributedText.length)
        attributedText.enumerateAttribute(.link, in: fullRange) { value, range, _ in
            guard let value else { return }
            displayText.removeAttribute(.link, range: range)
            displayText.addAttribute(chatMessageLinkAttribute, value: value, range: range)
        }
        return displayText
    }

    func linkURL(at location: Int) -> URL? {
        guard location >= 0, location < textView.attributedText.length else { return nil }
        let value = textView.attributedText.attribute(chatMessageLinkAttribute, at: location, effectiveRange: nil)
        if let url = value as? URL {
            return url
        }
        if let urlString = value as? String {
            return URL(string: urlString)
        }
        return nil
    }
}
