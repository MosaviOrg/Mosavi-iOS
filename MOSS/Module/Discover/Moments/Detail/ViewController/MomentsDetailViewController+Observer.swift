//
//  MomentsDetailViewController+Observer.swift
//  MOSS
//

import MossClientDB
import MossKit

extension MomentsDetailViewController {
    func addObservers() {
        NotificationCenter.default.addObserver(self, selector: #selector(postDidDelete(_:)), name: .momentsPostDidDelete, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(postDidLike(_:)), name: .momentsPostDidLike, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(postDidUnlike(_:)), name: .momentsPostDidUnlike, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(momentsPostDidReply(_:)), name: .momentsPostDidReply, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(momentsPostDidDeleteReply(_:)), name: .momentsPostDidDeleteReply, object: nil)
    }

    @objc private func postDidDelete(_ notification: Notification) {
        guard let postID = notification.object as? String,
              postID == viewModel.postID else {
            return
        }
        MMILog("MomentsDetailViewController postDidDelete \(postID)")
        DispatchQueue.asyncMain { [weak self] in
            guard let self else { return }
            viewModel.deletePostModel()
            pageState = .empty(nil)
        }
    }

    @objc private func postDidLike(_ notification: Notification) {
        guard let postID = notification.object as? String,
              postID == viewModel.postID else {
            return
        }
        let entity = notification.userInfo?[MomentsPostUserInfoKey.entity]
        guard let likesEntity = entity as? PostLikesEntity else {
            return
        }
        MMILog("MomentsDetailViewController postDidLike \(postID) likeID:\(likesEntity.likeId)")
        DispatchQueue.asyncMain { [weak self] in
            guard let self else { return }
            viewModel.postModel?.appendLikeEntity(likesEntity)
            refreshUI()
        }
    }

    @objc private func postDidUnlike(_ notification: Notification) {
        guard let postID = notification.object as? String,
              postID == viewModel.postID else {
            return
        }
        let userInfo = notification.userInfo
        guard let likeID = userInfo?[MomentsPostUserInfoKey.likeID] as? String else {
            return
        }
        MMILog("MomentsDetailViewController postDidUnlike \(postID) likeID:\(likeID)")
        DispatchQueue.asyncMain { [weak self] in
            guard let self else { return }
            viewModel.postModel?.removeLikeEntity(likeID)
            refreshUI()
        }
    }

    @objc private func momentsPostDidReply(_ notification: Notification) {
        guard let postID = notification.object as? String,
              postID == viewModel.postID else {
            return
        }
        let entity = notification.userInfo?[MomentsPostUserInfoKey.entity]
        guard let replyEntity = entity as? PostReplyEntity else {
            return
        }
        MMILog("MomentsDetailViewController momentsPostDidReply \(postID) replyID:\(replyEntity.replyId)")
        DispatchQueue.asyncMain { [weak self] in
            guard let self else { return }
            viewModel.postModel?.appendReplyEntity(replyEntity)
            refreshUI()
        }
    }

    @objc private func momentsPostDidDeleteReply(_ notification: Notification) {
        guard let postID = notification.object as? String,
              postID == viewModel.postID else {
            return
        }
        let replyID = notification.userInfo?[MomentsPostUserInfoKey.replyID] as? String
        guard let replyID else {
            return
        }
        MMILog("MomentsDetailViewController momentsPostDidDeleteReply \(postID) replyID:\(replyID)")
        DispatchQueue.asyncMain { [weak self] in
            guard let self else { return }
            viewModel.postModel?.removeReplyEntity(replyID)
            refreshUI()
        }
    }
}
