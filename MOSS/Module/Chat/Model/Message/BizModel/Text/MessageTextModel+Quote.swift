//
//  MessageTextModel+Quote.swift
//  MOSS
//

import MossKit

extension MessageTextModel {
    var maxQuoteMediaWidth: CGFloat {
        return ceil(SCREEN_WIDTH * 0.60)
    }

    var maxQuoteTextWidth: CGFloat {
        return maxWidth - MessageCellBaseUI.Quote.lrPadding * 2.0
    }

    func calculateDeletedQuoteSize() -> CGSize {
        let quoteText = "chat_quoted_deleted".localized
        let textRect = layoutModel.quoteTextRect(text: quoteText, maxWidth: maxQuoteTextWidth)
        let width = ceil(textRect.width) + MessageCellBaseUI.Quote.lrPadding * 2.0
        let height = MessageCellBaseUI.Quote.textMinHeight + 2.0 * 2
        quoteModel?.layoutModel.quoteTextLine = 1
        return .init(width: width, height: height)
    }

    func calculateRecallQuoteSize() -> CGSize {
        let quoteText = quoteModel?.cellQuoteText ?? ""
        let textRect = layoutModel.quoteTextRect(text: quoteText, maxWidth: maxQuoteTextWidth)
        let width = ceil(textRect.width) + MessageCellBaseUI.Quote.lrPadding * 2.0
        let height = MessageCellBaseUI.Quote.textMinHeight + 2.0 * 2
        quoteModel?.layoutModel.quoteTextLine = 1
        return .init(width: width, height: height)
    }

    func calculateTextQuoteSize() -> CGSize {
        let quoteText = quoteModel?.cellQuoteText ?? ""
        let textRect = layoutModel.quoteTextRect(text: quoteText, maxWidth: maxQuoteTextWidth)
        let textHeight = ceil(textRect.height)
        if textHeight > ceil(CHAT_QUOTE_TEXT_FONT.lineHeight) {
            let height = MessageCellBaseUI.Quote.textMaxHeight + 2.0 * 2
            return .init(width: maxWidth, height: height)
        } else {
            let width = ceil(textRect.width) + MessageCellBaseUI.Quote.lrPadding * 2.0
            let height = MessageCellBaseUI.Quote.textMinHeight + 2.0 * 2
            quoteModel?.layoutModel.quoteTextLine = 1
            return .init(width: width, height: height)
        }
    }

    func calculateMediaQuoteSize() -> CGSize {
        let textSideWidth = MessageCellBaseUI.Quote.lrPadding * 2.0 + MessageCellBaseUI.Quote.imageWH + 4.0
        let maxQuoteTextWidth = maxQuoteMediaWidth - textSideWidth
        let quoteText = quoteModel?.cellQuoteText ?? ""
        let textRect = layoutModel.quoteTextRect(text: quoteText, maxWidth: maxQuoteTextWidth)
        let textHeight = ceil(textRect.height)
        if textHeight > ceil(CHAT_QUOTE_TEXT_FONT.lineHeight) {
            return .init(width: maxQuoteMediaWidth, height: MessageCellBaseUI.Quote.contentHeight)
        } else {
            let width = ceil(textRect.width) + textSideWidth
            quoteModel?.layoutModel.quoteTextLine = 1
            return .init(width: width, height: MessageCellBaseUI.Quote.contentHeight)
        }
    }
}
