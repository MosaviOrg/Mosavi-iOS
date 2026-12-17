//
//  MomentsPostModel+Likes.swift
//  MOSS
//

import MossClientDB

extension MomentsPostModel {

    func calculateLikesLayout() {
        if isDetail {
            layout.likesHeight = likesModel.layout.detailHeight
        } else {
            layout.likesHeight = likesModel.layout.feedHeight
        }
    }

    func appendLikeEntity(_ entity: PostLikesEntity) {
        self.likesModel.appendLikes(for: entity)
        calculateLikesLayout()
    }

    func removeLikeEntity(_ likeID: String) {
        self.likesModel.removeLikes(for: likeID)
        calculateLikesLayout()
    }
}
