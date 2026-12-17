//
//  MomentsPostModel.swift
//  MOSS
//

import MossClientDB
import MossKit
import MossNostrKit

protocol MomentsPostModelDelegate: AnyObject {
    func modelDidUpdated(model: MomentsPostModel)
}

class MomentsPostModel: MomentsBaseModel {
    weak var delegate: MomentsPostModelDelegate?
    internal let replyLock = NSLock()

    let postID: String
    let pubkey: String
    let publishedAt: Date
    let layout = MomentsPostLayoutModel()

    /// Content
    var contentModel = MomentsPostContentModel()

    /// Likes
    var likesModel = MomentsPostLikesModel()

    /// Replies
    var replyModels: [MomentsPostReplyModel] = []
    var repliesCount: Int = 0

    var userManager: MomentsUserManager? {
        return momentsService?.userManager
    }
    var userModel: MomentsUserModel? {
        return userManager?.userModel(for: pubkey)
    }

    /// Whether the post was published by the current user
    var isSelf: Bool {
        return pubkey == AccountServiceInstance()?.loginPubkey
    }

    // MARK: - Init

    init(postID: String, pubkey: String, publishedAt: Date) {
        self.postID = postID
        self.pubkey = pubkey
        self.publishedAt = publishedAt
    }

    convenience init(postID: String, pubkey: String, publishedAt: Int64) {
        let date = Date(timeIntervalSince1970: TimeInterval(publishedAt) / 1000.0)
        self.init(postID: postID, pubkey: pubkey, publishedAt: date)
    }

    /// Init post model for feed
    convenience init(with entity: PostEntity) {
        self.init(postID: entity.postId, pubkey: entity.authorPubkey, publishedAt: entity.publishedAt)
        self.contentModel = MomentsPostContentModel(with: entity)

        self.likesModel = MomentsPostLikesModel(with: entity)

        self.replyModels = entity.replyList.map { MomentsPostReplyModel(with: $0) }
        self.repliesCount = entity.repliesCount
        calculateLayout()
    }

    func updateModel(with entity: PostEntity) {
        self.contentModel.updateModel(with: entity)

        self.likesModel.updateModel(with: entity)

        self.replyModels = entity.replyList.map({ replyEntity in
            if isDetail {
                return MomentsPostReplyModel(detailWith: replyEntity)
            } else {
                return MomentsPostReplyModel(with: replyEntity)
            }
        })
        self.repliesCount = entity.repliesCount

        calculateLayout()
    }

    /// Expand or collapse the content
    func toggleOverflowState() {
        contentModel.layout.textLayout.toggleOverflowState()
        layout.contentHeight = contentModel.layout.height
    }

    /// Rebuild the YYText rich text when switching dark mode
    func rebuildAttributedText() {
        contentModel.buildContents()
        likesModel.buildAttributedText()
        replyModels.forEach { $0.buildContentText() }
    }

    // MARK: - Layout

    func calculateLayout() {
        layout.contentHeight = contentModel.layout.height
        if let localInfoModel {
            layout.localInfoHeight = localInfoModel.height
        }
        calculateLikesLayout()
        caclulateReplyLayout()
    }

    // MARK: - Notify

    func notifyModelUpdated() {
        DispatchQueue.asyncMain { [weak self] in
            guard let self else { return }
            delegate?.modelDidUpdated(model: self)
        }
    }
}
