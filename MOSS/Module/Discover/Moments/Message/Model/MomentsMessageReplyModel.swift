//
//  MomentsMessageReplyModel.swift
//  MOSS
//

import MossClientDB
import MossClientUI
import YYText

/// Interaction message reply model
class MomentsMessageReplyModel: MomentsMessageModel {
    let data: MomentsPostReply

    override var modelID: String {
        return data.replyId
    }

    var attributedText = NSAttributedString()

    /// Whether this comment is deleted
    var isDeleted: Bool {
        return data.deletedAt != nil
    }

    /// Text size
    var textViewSize: CGSize = .zero
    /// Maximum text height
    var maxTextViewHeight: CGFloat {
        return Self.lineHeight * 2
    }
    /// cell height
    override var cellHeight: CGFloat {
        if textViewSize.height > maxTextViewHeight {
            return MomentsMessageBaseUI.cellHeight(with: maxTextViewHeight)
        }
        return MomentsMessageBaseUI.cellHeight(with: textViewSize.height)
    }

    init(post: MomentsPost, reply: MomentsPostReply) {
        self.data = reply
        super.init(post: post)

        self.interactionDate = Date(timeIntervalSince1970: TimeInterval(reply.publishedAt) / 1000.0)
        self.interactionPubkey = reply.authorPubkey

        buildContentText()
        calculateTextViewHeight(attributedText)
    }

    convenience init?(with entity: MomentsInteractionEntity) throws {
        let post = try entity.post.parse(to: MomentsPost.self)
        let reply = try entity.reply?.parse(to: MomentsPostReply.self)
        guard let reply else {
            return nil
        }
        self.init(post: post, reply: reply)
        self.insertedAt = entity.insertedAt
    }

    func buildContentText() {
        let mutableText = NSMutableAttributedString()
        /* Comment deleted */
        if isDeleted {
            add(deletedTextTo: mutableText)
            let paragraphStyle = NSMutableParagraphStyle()
            paragraphStyle.minimumLineHeight = Self.lineHeight
            paragraphStyle.maximumLineHeight = Self.lineHeight
            mutableText.addAttribute(.paragraphStyle, value: paragraphStyle, range: NSRange(location: 0, length: mutableText.length))

            self.attributedText = mutableText
            return
        }

        /* replyTo */
        add(replyTo: data.replyToPubkey, to: mutableText)
        /* Colon */
        if let replyToPubkey = data.replyToPubkey, !replyToPubkey.isEmpty {
            add(colonTo: mutableText)
        }

        /* Body text */
        add(content: data.content, to: mutableText)

        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.minimumLineHeight = Self.lineHeight
        paragraphStyle.maximumLineHeight = Self.lineHeight
        mutableText.addAttribute(.paragraphStyle, value: paragraphStyle, range: NSRange(location: 0, length: mutableText.length))

        self.attributedText = mutableText
    }

    func calculateTextViewHeight(_ attributedString: NSAttributedString) {
        let maxWidth = MomentsMessageBaseUI.maxContainerWidth
        let container = YYTextContainer(size: CGSize(width: maxWidth, height: CGFloat.greatestFiniteMagnitude))
        if let layout = YYTextLayout(container: container, text: attributedString) {
            textViewSize = .init(width: maxWidth, height: layout.textBoundingSize.height)
        }
    }

    // MARK: - private
    static let LINK_FONT_COLOR: UIColor = UIColor.textColorMoments
    static let TEXT_FONT_COLOR: UIColor = UIColor.textColorSecondary
    static let FONT: UIFont = UIFont.pingFangRegular(ofSize: .bodySmall)

    static var lineHeight: CGFloat {
        return ceil(FONT.lineHeight) + 1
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

        mutableText.append(NSAttributedString(string: userName, attributes: linkAttributes))
    }

    /// Appends the colon
    private func add(colonTo mutableText: NSMutableAttributedString) {
        mutableText.append(NSAttributedString(string: ": ", attributes: textAttributes))
    }

    /// Appends the body text
    private func add(content: String, to mutableText: NSMutableAttributedString) {
        // Apply basic styling to plain text
        let regularText = NSAttributedString(string: content, attributes: textAttributes)
        mutableText.append(regularText)

    }

    /// Appends the deleted text
    private func add(deletedTextTo mutableText: NSMutableAttributedString) {
        let text = "moments_feed_message_center_comment_deleted".localized
        let deletedTextAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor.textColorPlaceholder.resolvedAppearanceColor,
            .font: Self.FONT,
            .backgroundColor: UIColor.bgColorComponent.resolvedAppearanceColor
        ]
        let regularText = NSAttributedString(string: text, attributes: deletedTextAttributes)
        mutableText.append(regularText)
    }
}
