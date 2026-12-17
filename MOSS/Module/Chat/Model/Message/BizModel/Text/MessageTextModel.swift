//
//  MessageTextModel.swift
//  MOSS
//

import MossClientDB
import UIKit
import MossKit

class MessageTextModel: MessageModel {
    var text: String = ""

    /// The full text attrText
    var attrText: AttributedString?

    /// TextCell display attrText, maybe truncated
    var cellAttrText: AttributedString?

    var moreTextRange: NSRange?

    let MORE_TEXT = "..." + "chat_long_msg_expand".localized

    // MARK: - override

    override var quoteText: String {
        let prefix = super.quoteText
        return prefix + text.cleanAndReplaceNewlines()
    }

    override var cellQuoteText: String {
        return quoteText
    }

    override func updateWithEntity(entity: MessageEntity) {
        super.updateWithEntity(entity: entity)
        text = entity.plaintext
        buildAttrText(entity: entity)
        // Only build cell attrText if current is not quote model
        if !isQuote {
            buildCellAttrText(entity: entity)
        }
        preloadEventIfNeeded(entity: entity)
    }

    let maxWidth = ceil(SCREEN_WIDTH * 0.70)
    let angleWidth = MessageCellBaseUI.Text.angleWidth
    let edgeInset = MessageCellBaseUI.Text.edgeInset
    let minTextHeight = MessageCellBaseUI.Text.minHeight
    var maxTextWidth: CGFloat { maxWidth - edgeInset * 2.0 - angleWidth }

    var displayedTextHeight: CGFloat {
        ceil(CHAT_TEXT_FONT.lineHeight) * CGFloat(AppSettings.Chat.maxDisplayedTextLines)
    }
    var foldedTextHeight: CGFloat {
        ceil(CHAT_TEXT_FONT.lineHeight) * CGFloat(AppSettings.Chat.maxFoldedTextLines)
    }

    override func calculateLayout() {
        super.calculateLayout()
        layoutModel.containerAvatarOffset = MessageCellBaseUI.Text.angleLeftOffset

        var size: CGSize = .zero
        if let cellAttrText {
            size = layoutModel.calculateTextSize(for: cellAttrText, maxWidth: maxTextWidth)
        } else if let attrText {
            size = layoutModel.calculateTextSize(for: attrText, maxWidth: maxTextWidth)
        } else {
            let attrText = AttributedString(text, attributes: .init([.font: CHAT_TEXT_FONT]))
            size = layoutModel.calculateTextSize(for: attrText, maxWidth: maxTextWidth)
        }
        let width = ceil(size.width) + edgeInset * 2.0 + angleWidth
        let height = max(ceil(size.height) + edgeInset * 2.0, minTextHeight)
        layoutModel.containerSize = .init(width: width, height: height)
    }

    // MARK: - Quote

    override func calculateQuoteLayout() {
        super.calculateQuoteLayout()
        guard let quoteModel else {
           return
        }
        var size: CGSize = .zero
        if quoteModel.deletedAt > 0 {
            // Quote message has been deleted
            size = calculateDeletedQuoteSize()
        } else {
            switch quoteModel.messageType.semanticType {
            case .text, .voice, .dmCall, .file:
                size = calculateTextQuoteSize()
            case .image, .video, .contact, .groupCard, .channelCard:
                size = calculateMediaQuoteSize()
            case .recall:
                size = calculateRecallQuoteSize()
            default:
                break
            }
        }
        layoutModel.quoteTopOffset = MessageCellBaseUI.Quote.cellOffset
        layoutModel.quoteSize = size
    }

    // MARK: - Private

    private func buildAttrText(entity: MessageEntity) {
        let parsedTexts = entity.parsedTexts
        guard parsedTexts.count > 0 else {
            return
        }
        let nsAttrText = NSMutableAttributedString()
        parsedTexts.forEach { parsedText in
            switch parsedText {
            case .nprofile(let content, _),
                 .nevent(let content, _),
                 .npub(let content, _),
                 .note(let content, _),
                 .nrelay(let content, _),
                 .naddr(let content, _):
                let _attrText = NSAttributedString(string: content, attributes: textAttributes)
                nsAttrText.append(_attrText)
            case .link(let content, let url),
                 .image(let content, let url, _, _):
                let _attrText = NSMutableAttributedString(string: content, attributes: linkAttributes)
                _attrText.addAttributes([.link: url], range: NSRange(location: 0, length: _attrText.length))
                nsAttrText.append(_attrText)
            case .text(let content):
                let _attrText = NSAttributedString(string: content, attributes: textAttributes)
                nsAttrText.append(_attrText)
            }
        }
        let attrText = AttributedString(nsAttrText)
        self.attrText = attrText
    }

    private func buildCellAttrText(entity: MessageEntity) {
        guard let attrText else { return }

        let visibleCharacters = maxVisibleCharacters(in: attrText, maxWidth: maxTextWidth, maxHeight: foldedTextHeight)
        let fullAttrText = NSAttributedString(attrText)
        guard visibleCharacters < fullAttrText.length else {
            self.cellAttrText = attrText
            return
        }

        // Extract content from the original rich text, keeping the link color and full URL attributes.
        let visibleRange = NSRange(location: 0, length: min(visibleCharacters, fullAttrText.length))
        let visibleAttrText = fullAttrText.attributedSubstring(from: visibleRange)
        let truncatedAttrText = NSMutableAttributedString(
            attributedString: truncatedAddMoreText(
                with: visibleAttrText,
                maxWidth: maxTextWidth,
                maxHeight: displayedTextHeight
            )
        )

        let moreTextLength = ("chat_long_msg_expand".localized as NSString).length
        let truncatedAttrTextLength = truncatedAttrText.length
        let moreTextRange = NSRange(location: truncatedAttrTextLength - moreTextLength, length: moreTextLength)

        truncatedAttrText.addAttribute(.foregroundColor, value: UIColor.friend3, range: moreTextRange)

        self.cellAttrText = AttributedString(truncatedAttrText)
        self.moreTextRange = moreTextRange
    }
}
