//
//  MomentsSubscriber+NewPost.swift
//  MOSS
//

import MossClientDB

extension SettingsEntityName {
    /// Latest post MomentsPost (json string)
    static var newPostOfMoments = registerName("newPostOfMoments")
}

extension MomentsSubscriber {
    func initNewPost() {
        let post: MomentsPost? = SettingsOpr.shared.findByName(name: .newPostOfMoments)
        updateNewPost(post)
    }

    /// Updates the latest post
    /// Set to nil after the user refreshes the list
    /// - Parameter post: The new post; nil means clear the latest
    func updateNewPost(_ post: MomentsPost?) {
        queue.async { [weak self] in
            guard let self else { return }
            if let newPost, let post, newPost.publishedAt >= post.publishedAt {
                return  // Only handle posts newer than the current latest post
            }
            newPost = post
            updateNewPostInDB(post)
            NotificationCenter.default.post(name: .momentsNewPostDidUpdate, object: post)
        }
    }

    /// Saves the latest post to the database
    private func updateNewPostInDB(_ post: MomentsPost?) {
        if let post {
            try? SettingsOpr.shared.upsert(name: .newPostOfMoments, value: post)
        } else {
            try? SettingsOpr.shared.delete(name: .newPostOfMoments)
        }
    }
}
