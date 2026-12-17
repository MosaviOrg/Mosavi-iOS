//
//  MessageTextModel+Layout.swift
//  MOSS
//

extension MessageTextModel {

    /// Computes the truncated rich text and appends "... more"
    ///
    /// Keeps the original attributes of the visible content and removes characters one by one until `MORE_TEXT` fits completely.
    /// Even if a link is truncated, the `.link` attribute pointing to the full URL is preserved.
    func truncatedAddMoreText(
        with attrText: NSAttributedString,
        maxWidth: CGFloat,
        maxHeight: CGFloat
    ) -> NSAttributedString {
        let visibleAttrText = NSMutableAttributedString(attributedString: attrText)
        let moreAttrText = NSAttributedString(string: MORE_TEXT, attributes: textAttributes)
        let measurementPadding = NSAttributedString(string: "✖️", attributes: textAttributes)

        while visibleAttrText.length > 0 {
            // Append the more text separately so it does not inherit the preceding link's `.link` attribute.
            let truncatedAttrText = NSMutableAttributedString(attributedString: visibleAttrText)
            truncatedAttrText.append(moreAttrText)

            let measurementAttrText = NSMutableAttributedString(attributedString: truncatedAttrText)
            measurementAttrText.append(measurementPadding)
            let boundingRect = measurementAttrText.boundingRect(
                with: .init(width: maxWidth, height: .greatestFiniteMagnitude),
                options: [.usesLineFragmentOrigin, .usesFontLeading],
                context: nil
            )

            if boundingRect.height <= maxHeight {
                return truncatedAttrText
            }

            // Delete by whole characters to avoid truncating composed characters such as emoji.
            let lastCharacterRange = (visibleAttrText.string as NSString)
                .rangeOfComposedCharacterSequence(at: visibleAttrText.length - 1)
            visibleAttrText.deleteCharacters(in: lastCharacterRange)
        }

        return moreAttrText
    }

    /// Computes the number of visible characters of the text within the given max width and height
    ///
    /// This function uses `NSLayoutManager` and `NSTextStorage` to compute the maximum number of visible characters within the given size,
    /// ensuring the text does not exceed the available space.
    func maxVisibleCharacters(in attrText: AttributedString, maxWidth: CGFloat, maxHeight: CGFloat) -> Int {
        let textStorage = NSTextStorage(attrText)
        let textContainer = NSTextContainer(size: CGSize(width: maxWidth, height: maxHeight))
        let layoutManager = NSLayoutManager()
        layoutManager.addTextContainer(textContainer)
        textStorage.addLayoutManager(layoutManager)

        // Compute the displayable text range
        let visibleGlyphRange = layoutManager.glyphRange(for: textContainer)
        let visibleCharacterRange = layoutManager.characterRange(forGlyphRange: visibleGlyphRange, actualGlyphRange: nil)

        return visibleCharacterRange.length
    }
}
