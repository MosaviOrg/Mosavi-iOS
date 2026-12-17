//
//  MomentsPostReplyModel+Detail.swift
//  MOSS
//

import MossClientDB
import MossClientUI

extension MomentsPostReplyModel {
    static var isDetailKey: UInt8 = 0
    var isDetail: Bool {
        get {
            return objc_getAssociatedObject(self, &Self.isDetailKey) as? Bool ?? false
        }
        set {
             objc_setAssociatedObject(self, &Self.isDetailKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    /// Init post reply model for detail
    convenience init(detailWith entity: PostReplyEntity) {
        self.init(postID: entity.postId,
                  replyID: entity.replyId,
                  publishedAt: entity.publishedAt)
        self.publishedAtText = TimeTextFormatter.normalTimeText(time: publishedAt)
        self.authorPubkey = entity.authorPubkey
        self.replyToPubkey = entity.replyToPubkey
        self.content = entity.content
        self.parsedTexts = entity.parsedTexts

        self.isDetail = true
        self.layout.textLayout.maxWidth = MomentsPostBaseUI.Reply.detailMaxWidth
        self.layout.textLayout.overflowState = .ignore

        buildContentText()
        calculateLayout()
    }

    func copyAsDetail() -> MomentsPostReplyModel {
        let copy = MomentsPostReplyModel(postID: postID,
                                         replyID: replyID,
                                         publishedAt: publishedAt)
        copy.publishedAtText = TimeTextFormatter.normalTimeText(time: publishedAt)
        copy.authorPubkey = authorPubkey
        copy.replyToPubkey = replyToPubkey
        copy.content = content
        copy.parsedTexts = parsedTexts

        copy.isDetail = true
        copy.layout.textLayout.maxWidth = MomentsPostBaseUI.Reply.detailMaxWidth
        copy.layout.textLayout.overflowState = .ignore

        copy.buildContentText()
        copy.calculateLayout()
        return copy
    }
}
