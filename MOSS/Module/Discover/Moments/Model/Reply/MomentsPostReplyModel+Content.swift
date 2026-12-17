//
//  MomentsPostReplyModel+Content.swift
//  MOSS
//

import MossClientUI
import MossKit
import YYText

extension MomentsPostReplyModel {

    func buildFeedContentText() -> NSAttributedString {
        let mutableText = NSMutableAttributedString()

        /* author */
        add(author: authorPubkey, to: mutableText)
        /* replyTo */
        add(replyTo: replyToPubkey, to: mutableText)
        /* Colon */
        add(colonTo: mutableText)
        // Record the start position of the body text
        attributedContentStartIndex = mutableText.length
        /* Body text */
        add(content: content, to: mutableText)

        // Paragraph style: break lines by character
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.minimumLineHeight = Self.lineHeight
        paragraphStyle.maximumLineHeight = Self.lineHeight
        mutableText.addAttribute(.paragraphStyle, value: paragraphStyle, range: NSRange(location: 0, length: mutableText.length))

        return mutableText
    }

    func buildDetailContentText() -> NSAttributedString {
        let mutableText = NSMutableAttributedString()

        if let replyToPubkey, !replyToPubkey.isEmpty {
            /* replyTo */
            add(replyTo: replyToPubkey, to: mutableText)
            /* Colon */
            add(colonTo: mutableText)
        }
        // Record the start position of the body text
        attributedContentStartIndex = mutableText.length
        /* Body text */
        add(content: content, to: mutableText)

        // Paragraph style: break lines by character
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.minimumLineHeight = Self.lineHeight
        paragraphStyle.maximumLineHeight = Self.lineHeight
        mutableText.addAttribute(.paragraphStyle, value: paragraphStyle, range: NSRange(location: 0, length: mutableText.length))

        return mutableText
    }

    /// Creates the "Full text" truncation token
    func createTruncationToken(action: (() -> Void)? = nil) -> NSAttributedString {
        let text = "..." + "moments_feed_post_text_expand_btn".localized
        let moreText = NSMutableAttributedString(string: text, attributes: textAttributes)

        // Set the style of "Full text"
        let moreRange = (moreText.string as NSString).range(of: "moments_feed_post_text_expand_btn".localized)
        moreText.addAttributes(linkAttributes, range: moreRange)

        // Create the highlight effect
        let highlight = YYTextHighlight()
        highlight.tapAction = { _, _, _, _ in
            action?()
        }
        moreText.yy_setTextHighlight(highlight, range: moreRange)

        // Create the "Full text" label
        let moreLabel = YYLabel()
        moreLabel.attributedText = moreText
        moreLabel.sizeToFit()

        // Create the truncation token
        return NSAttributedString.yy_attachmentString(
            withContent: moreLabel,
            contentMode: .center,
            attachmentSize: moreLabel.frame.size,
            alignTo: MomentsPostReplyModel.FONT,
            alignment: .center
        )
    }

    // MARK: - Private Methods

    static let LINK_FONT_COLOR: UIColor = UIColor.textColorMoments
    static let TEXT_FONT_COLOR: UIColor = UIColor.textColorSecondary
    static let FONT: UIFont = UIFont.pingFangRegular(ofSize: .bodyMedium)

    static var lineHeight: CGFloat {
        return ceil(FONT.lineHeight)
    }

    /// Plain body text style
    private var textAttributes: [NSAttributedString.Key: Any] {
        return [
            .foregroundColor: Self.TEXT_FONT_COLOR.resolvedAppearanceColor,
            .font: Self.FONT
        ]
    }
    /// Link text style
    private var linkAttributes: [NSAttributedString.Key: Any] {
        return [
            .foregroundColor: Self.LINK_FONT_COLOR.resolvedAppearanceColor,
            .font: Self.FONT
        ]
    }

    /// Appends the author name
    private func add(author pubkey: String, to mutableText: NSMutableAttributedString) {
        guard let userManager = momentsService?.userManager else {
            return
        }
        let userModel = userManager.userModel(for: pubkey)
        let userName = userModel.shortenUserName

        let nameRange = NSRange(location: mutableText.length, length: userName.count)
        mutableText.append(NSAttributedString(string: userName, attributes: linkAttributes))

        let highlight = YYTextHighlight()
        highlight.tapAction = { [weak self] _, _, _, _ in
            guard self != nil else { return }
            // push to profile
            ContactServiceInstance()?.pushContactProfile(with: pubkey)
        }
        mutableText.yy_setTextHighlight(highlight, range: nameRange)
    }

    /// Appends the name of the user being replied to
    private func add(replyTo pubkey: String?, to mutableText: NSMutableAttributedString) {
        // Only append if pubkey exists
        guard let pubkey, !pubkey.isEmpty else {
            return
        }
        guard let userManager = momentsService?.userManager else {
            return
        }
        let userModel = userManager.userModel(for: pubkey)
        let userName = userModel.shortenUserName

        mutableText.append(NSAttributedString(string: "moments_feed_post_comment_reply_verb".localized, attributes: textAttributes))

        let nameRange = NSRange(location: mutableText.length, length: userName.count)
        mutableText.append(NSAttributedString(string: userName, attributes: linkAttributes))

        let highlight = YYTextHighlight()
        highlight.tapAction = { [weak self] _, _, _, _ in
            guard self != nil else { return }
            // push to profile
            ContactServiceInstance()?.pushContactProfile(with: pubkey)
        }
        mutableText.yy_setTextHighlight(highlight, range: nameRange)
    }

    /// Appends the colon
    private func add(colonTo mutableText: NSMutableAttributedString) {
        mutableText.append(NSAttributedString(string: ": ", attributes: textAttributes))
    }

    /// Appends plain text
    private func add(content: String, to mutableText: NSMutableAttributedString) {
        let regularText = NSAttributedString(string: content, attributes: textAttributes)
        mutableText.append(regularText)
    }
}
