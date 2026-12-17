//
//  MomentsFeedManager+Local.swift
//  MOSS
//

import MossClientDB

extension MomentsFeedManager {

    var postOpr: PostOpr {
        return PostOpr.shared
    }

    func addLocalObservers() {
        NotificationCenter.default.addObserver(self, selector: #selector(localPostDidCreate(_:)), name: .momentsLocalPostDidCreate, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(localPostDidDelete(_:)), name: .momentsLocalPostDidDelete, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(localPostDidPublish(_:)), name: .momentsLocalPostDidPublish, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(localPostDidupdate(_:)), name: .momentsLocalPostDidUpdate, object: nil)
    }

    func initLocalPostList() async {
        let localPostList = await fetchLocalPostList()
        MMILog("MomentsFeedManager initLocalPostList count: \(localPostList.count)")
        safeSetLocalPostList(localPostList)
    }

    func fetchLocalPostList() async -> [MomentsPostModel] {
        let localPosts = postOpr.localPostList()
        let list = localPosts.compactMap { localPost in
            return MomentsPostModel(localPostEntity: localPost)
        }
        return list
    }

    @objc private func localPostDidCreate(_ notification: Notification) {
        guard let localPostID = notification.object as? String,
              let localPost = postOpr.findLocalPost(localPostID: localPostID) else {
            return
        }
        let postModel = MomentsPostModel(localPostEntity: localPost)
        var localList = localPostList
        localList.insert(postModel, at: 0)
        safeSetLocalPostList(localList)
        delegate?.momentsFeedManager(self, didInsertLocalPost: localPostID)
    }

    @objc private func localPostDidDelete(_ notification: Notification) {
        guard let localPostID = notification.object as? String else {
            return
        }
        var localList = localPostList
        let index = localList.firstIndex(where: { $0.postID == localPostID })
        if let index {
            localList.remove(at: index)
            safeSetLocalPostList(localList)
            delegate?.momentsFeedManager(self, didDeleteLocalPost: localPostID)
        }
    }

    @objc private func localPostDidupdate(_ notification: Notification) {
        guard let localPostID = notification.object as? String,
              let localPost = postOpr.findLocalPost(localPostID: localPostID) else {
            return
        }
        let findModel = localPostList.first(where: { $0.postID == localPostID })
        findModel?.updateModel(with: localPost)
        findModel?.notifyModelUpdated()
        delegate?.momentsFeedManager(self, didUpdateLocalPost: localPostID)
    }

    @objc private func localPostDidPublish(_ notification: Notification) {
        let userInfo = notification.userInfo
        guard let localPostID = userInfo?[MomentsLocalPostUserInfoKey.localPostID] as? String,
              let postID = userInfo?[MomentsLocalPostUserInfoKey.postID] as? String else {
            return
        }
        var localList = localPostList
        let localIndex = localList.firstIndex(where: { $0.postID == localPostID })
        if let localIndex {
            localList.remove(at: localIndex)
        }
        var list = postList
        if let postEntity = postOpr.findPost(id: postID, source: source) {
            let postModel = MomentsPostModel(with: postEntity)
            list.insert(postModel, at: 0)
        }
        safeSetLocalPostList(localList)
        safeSetPostList(list)
        delegate?.momentsFeedManager(self, didPublishLocalPost: localPostID, postID: postID)
    }
}
