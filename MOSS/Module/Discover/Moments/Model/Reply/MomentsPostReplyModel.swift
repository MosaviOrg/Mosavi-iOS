//
//  MomentsPostReplyModel.swift
//  MOSS
//

import MossClientDB

class MomentsPostReplyModel: Copyable {
    private(set) var layout = MomentsPostReplyLayoutModel()

    var isOverflow: Bool {
        return layout.textLayout.overflowState == .collapsed
    }

    let postID: String
    let replyID: String
    let publishedAt: Date
    /// publishedAt string for the UI
    var publishedAtText: String?

    var userManager: MomentsUserManager? {
        return momentsService?.userManager
    }
    /// Author of the reply
    var authorPubkey = ""
    var userModel: MomentsUserModel? {
        return userManager?.userModel(for: authorPubkey)
    }

    /// User being replied to; may be nil
    var replyToPubkey: String?
    var replyToUserModel: MomentsUserModel? {
        guard let replyToPubkey else { return nil }
        return userManager?.userModel(for: replyToPubkey)
    }

    /// Whether the comment was published by the current user
    var isSelf: Bool {
        return authorPubkey == AccountServiceInstance()?.loginPubkey
    }

    var content: String = ""
    var parsedTexts: [ParsedText] = []
    var attributedText = NSAttributedString()
    /// Records the start position of the body text
    var attributedContentStartIndex: Int?

    init(postID: String, replyID: String, publishedAt: Date) {
        self.postID = postID
        self.replyID = replyID
        self.publishedAt = publishedAt
    }

    convenience init(postID: String, replyID: String, publishedAt: Int64) {
        let date = Date(timeIntervalSince1970: TimeInterval(publishedAt) / 1000.0)
        self.init(postID: postID, replyID: replyID, publishedAt: date)
    }

    /// Init post reply model for feed
    convenience init(with entity: PostReplyEntity) {
        self.init(postID: entity.postId, replyID: entity.replyId, publishedAt: entity.publishedAt)
        self.authorPubkey = entity.authorPubkey
        self.replyToPubkey = entity.replyToPubkey
        self.content = entity.content
        self.parsedTexts = entity.parsedTexts

        self.layout.textLayout.maxWidth = MomentsPostBaseUI.Reply.feedMaxWidth

        buildContentText()
        calculateLayout()
    }

    func updateModel(with entity: PostReplyEntity) {
        buildContentText()
        calculateLayout()
    }

    func buildContentText() {
        if isDetail {
            attributedText = buildDetailContentText()
        } else {
            attributedText = buildFeedContentText()
        }
    }

    func calculateLayout() {
        layout.textLayout.calculateTextViewHeight(attributedText)
    }
}
