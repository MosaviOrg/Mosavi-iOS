//
//  MomentsFeedManager+Observer.swift
//  MOSS
//

import MossClientDB

extension MomentsFeedManager {
    func addObservers() {
        NotificationCenter.default.addObserver(self, selector: #selector(postDidDelete(_:)), name: .momentsPostDidDelete, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(postDidLike(_:)), name: .momentsPostDidLike, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(postDidUnlike(_:)), name: .momentsPostDidUnlike, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(momentsPostDidReply(_:)), name: .momentsPostDidReply, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(momentsPostDidDeleteReply(_:)), name: .momentsPostDidDeleteReply, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(momentsInteractionDidUpdate(_:)), name: .momentsInteractionDidUpdate, object: nil)
        addLocalObservers()
    }

    @objc private func postDidDelete(_ notification: Notification) {
        guard let postID = notification.object as? String else {
            return
        }
        MMILog("Moments feed \(config.source) delete post: \(postID)")
        let result = deletePost(postID: postID)
        if result {
            delegate?.momentsFeedManager(self, didDeletePost: postID)
        }
    }

    @objc private func postDidLike(_ notification: Notification) {
        guard let findModel = findModel(notification: notification) else {
            return
        }
        let entity = notification.userInfo?[MomentsPostUserInfoKey.entity]
        guard let likesEntity = entity as? PostLikesEntity else {
            return
        }
        MMILog("Moments feed \(config.source) post \(findModel.postID) did like: \(likesEntity.likeId)")
        findModel.appendLikeEntity(likesEntity)
        delegate?.momentsFeedManager(self, didUpdatePost: findModel.postID)
    }

    @objc private func postDidUnlike(_ notification: Notification) {
        guard let findModel = findModel(notification: notification) else {
            return
        }
        let userInfo = notification.userInfo
        guard let likeID = userInfo?[MomentsPostUserInfoKey.likeID] as? String else {
            return
        }
        MMILog("Moments feed \(config.source) post \(findModel.postID) did unlike: \(likeID)")
        findModel.removeLikeEntity(likeID)
        delegate?.momentsFeedManager(self, didUpdatePost: findModel.postID)
    }

    @objc private func momentsPostDidReply(_ notification: Notification) {
        guard let findModel = findModel(notification: notification) else {
            return
        }
        let entity = notification.userInfo?[MomentsPostUserInfoKey.entity]
        guard let replyEntity = entity as? PostReplyEntity else {
            return
        }
        MMILog("Moments feed \(config.source) post \(findModel.postID) did reply: \(replyEntity.replyId)")
        findModel.appendReplyEntity(replyEntity)
        delegate?.momentsFeedManager(self, didUpdatePost: findModel.postID)
    }

    @objc private func momentsPostDidDeleteReply(_ notification: Notification) {
        guard let findModel = findModel(notification: notification) else {
            return
        }
        let replyID = notification.userInfo?[MomentsPostUserInfoKey.replyID] as? String
        guard let replyID else {
            return
        }
        MMILog("Moments feed \(config.source) post \(findModel.postID) did delete reply: \(replyID)")
        findModel.removeReplyEntity(replyID)
        delegate?.momentsFeedManager(self, didUpdatePost: findModel.postID)
    }

    private func findModel(notification: Notification) -> MomentsPostModel? {
        guard let postID = notification.object as? String else {
            return nil
        }
        let findModel = postList.first(where: { $0.postID == postID })
        return findModel
    }

    /// Interaction message update; only effective on the square page
    @objc func momentsInteractionDidUpdate(_ notification: Notification) {
        guard config.source == .square else {
            return
        }

        if notification.object == nil {
            MMILog("Moments feed \(config.source) interaction did reset")
            delegate?.momentsFeedManager(self, didUpdateInteraction: nil)
            return
        }

        guard let data = notification.object as? MomentsSubscriber.InteractionData else {
            return
        }
        MMILog("Moments feed \(config.source) interaction did update: \(data)")
        delegate?.momentsFeedManager(self, didUpdateInteraction: data)
    }
}
