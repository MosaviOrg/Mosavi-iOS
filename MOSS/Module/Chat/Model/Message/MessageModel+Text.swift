//
//  MessageModel+Text.swift
//  MOSS
//

extension MessageModel {
    var textAttributes: [NSAttributedString.Key: Any] {
        let isSelf = ownerType == .`self`
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.minimumLineHeight = ceil(CHAT_TEXT_FONT.lineHeight)
        paragraphStyle.maximumLineHeight = ceil(CHAT_TEXT_FONT.lineHeight)
        return [
            .font: CHAT_TEXT_FONT,
            .paragraphStyle: paragraphStyle,
            .foregroundColor: isSelf ? UIColor.black90 : UIColor.textColorPrimary
        ]
    }

    var linkAttributes: [NSAttributedString.Key: Any] {
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.minimumLineHeight = ceil(CHAT_TEXT_FONT.lineHeight)
        paragraphStyle.maximumLineHeight = ceil(CHAT_TEXT_FONT.lineHeight)
        return [
            .font: CHAT_TEXT_FONT,
            .paragraphStyle: paragraphStyle,
            .foregroundColor: UIColor.friend3
        ]
    }
}
