//
//  MomentsPostModel+Detail.swift
//  MOSS
//

import MossClientDB

extension MomentsPostModel {

    static var isDetailKey: UInt8 = 0
    var isDetail: Bool {
        get {
            return objc_getAssociatedObject(self, &MomentsPostModel.isDetailKey) as? Bool ?? false
        }
        set {
             objc_setAssociatedObject(self, &MomentsPostModel.isDetailKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    /// Init post model for detail
    convenience init(detailPostEntity: PostEntity) {
        self.init(postID: detailPostEntity.postId,
                  pubkey: detailPostEntity.authorPubkey,
                  publishedAt: detailPostEntity.publishedAt)
        self.contentModel = MomentsPostContentModel(detailPostEntity: detailPostEntity)

        self.likesModel = MomentsPostLikesModel(detailPostEntity: detailPostEntity)

        self.replyModels = detailPostEntity.replyList.map { MomentsPostReplyModel(detailWith: $0) }
        self.repliesCount = detailPostEntity.repliesCount

        self.isDetail = true
        calculateLayout()
    }

    func copyAsDetail() -> MomentsPostModel {
        let copy = MomentsPostModel(postID: self.postID,
                                    pubkey: self.pubkey,
                                    publishedAt: self.publishedAt)
        copy.contentModel = self.contentModel.copyAsDetail()

        copy.likesModel = self.likesModel.copyAsDetail()

        copy.replyModels = self.replyModels.map { $0.copyAsDetail() }
        copy.repliesCount = self.repliesCount

        copy.isDetail = true
        copy.calculateLayout()
        return copy
    }
}
