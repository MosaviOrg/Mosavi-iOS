//
//  MessageLayoutModel.swift
//  MOSS
//

import UIKit

class MessageLayoutModel: NSObject {

    /// Default is 8.0
    var containerTBPadding = MessageCellBaseUI.cellTBInset

    /// Default is 12.0
    var containerAvatarOffset = MessageCellBaseUI.avatarContainerOffset
    
    /// Default is 0.0, set if group/channel needs member identity line.
    var nameHeight: CGFloat = 0.0
    /// Spacing between member identity line and message bubble.
    var nameBottomOffset: CGFloat = 0.0

    var containerSize: CGSize = .zero

    var quoteTopOffset = 0.0
    var quoteSize: CGSize = .zero

    /// quote text number of lines, default is 2
    var quoteTextLine = 2

    var cellHeight: CGFloat {
        return nameHeight + nameBottomOffset + containerSize.height + containerTBPadding * 2.0 + quoteSize.height + quoteTopOffset
    }

    /// Normal text rect calculate
    /// - Parameters:
    ///   - text: Low priority, default use CHAT_TEXT_FONT
    ///   - attrText: Hight priority
    ///   - maxWidth: Max width
    func textRect(text: String? = nil, attrText: AttributedString? = nil, maxWidth: CGFloat) -> CGRect {
        var attributedText: NSAttributedString
        if let attrText {
            attributedText = NSAttributedString(attrText)
        } else if let text {
            attributedText = NSAttributedString(string: text, attributes: [.font: CHAT_TEXT_FONT])
        } else {
            return .zero
        }
        let size: CGSize = .init(width: maxWidth, height: .greatestFiniteMagnitude)
        let options: NSStringDrawingOptions = [.usesLineFragmentOrigin, .usesFontLeading]
        let textRect = attributedText.boundingRect(with: size, options: options, context: nil)
        return textRect
    }

    /// Quote text rect calculate
    func quoteTextRect(text: String, maxWidth: CGFloat) -> CGRect {
        let attributedText = NSAttributedString(string: text,
                                                attributes: [.font: CHAT_QUOTE_TEXT_FONT])
        let size: CGSize = .init(width: maxWidth, height: .greatestFiniteMagnitude)
        let options: NSStringDrawingOptions = [.usesLineFragmentOrigin, .usesFontLeading]
        let textRect = attributedText.boundingRect(with: size, options: options, context: nil)
        return textRect
    }

    /// Notification text rect calculate
    func notificationTextRect(text: String, maxWidth: CGFloat) -> CGRect {
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.minimumLineHeight = MessageCellBaseUI.Notification.lineHeight
        let attrs: [NSAttributedString.Key: Any] = [
            .paragraphStyle: paragraphStyle,
            .font: CHAT_NOTIFICATION_TEXT_FONT
        ]
        let attributedText = NSAttributedString(string: text, attributes: attrs)
        let size: CGSize = .init(width: maxWidth, height: .greatestFiniteMagnitude)
        let options: NSStringDrawingOptions = [.usesLineFragmentOrigin, .usesFontLeading]
        let textRect = attributedText.boundingRect(with: size, options: options, context: nil)
        return textRect
    }

    /// Calculates the size of text
    ///
    /// This method uses `NSTextStorage` and `NSLayoutManager` to calculate the rendered size of the given `AttributedString`
    /// within the constrained width `maxWidth`. Useful for dynamically adjusting text layout,
    /// ensuring the text does not exceed the intended display area.
    func calculateTextSize(for text: AttributedString?, maxWidth: CGFloat) -> CGSize {
        guard let text else { return .zero }

        let textStorage = NSTextStorage(text)
        let textContainer = NSTextContainer(size: .init(width: maxWidth, height: .greatestFiniteMagnitude))
        let layoutManager = NSLayoutManager()
        layoutManager.addTextContainer(textContainer)
        textStorage.addLayoutManager(layoutManager)

        return layoutManager.usedRect(for: textContainer).size
    }
}
