//
//  MomentsFeedPostCell+Likes.swift
//  MOSS
//

import SnapKit
import MossKit

extension MomentsFeedPostCell {
    func updateLikesView() {
        guard let likesModel = model?.likesModel, likesModel.likesList.count > 0 else {
            // Remove the view if there is no data
            removeLikesView()
            return
        }
        appendLikesViewIfNeeded()
        updateLikesConstraints()
        likesView?.updateUI(with: likesModel)
    }

    private func updateLikesConstraints() {
        guard let likesModel = model?.likesModel else { return }

        likesView?.snp.updateConstraints { make in
            make.height.equalTo(likesModel.layout.feedHeight)
        }
    }

    private func appendLikesViewIfNeeded() {
        guard self.likesView == nil, let likesModel = model?.likesModel, likesModel.likesList.count > 0 else { return }

        let likesView = MomentsFeedPostLikesView()
        self.likesView = likesView

        contentView.addSubview(likesView)
        likesView.snp.makeConstraints { make in
            make.top.equalTo(actionView.snp.bottom).offset(MomentsPostBaseUI.commonPadding)
            make.left.equalToSuperview().inset(MomentsPostBaseUI.Feed.contentPaddingL)
            make.right.equalToSuperview().inset(MomentsPostBaseUI.Feed.containerPaddingLR)
            make.height.equalTo(likesModel.layout.feedHeight)
        }
    }

    private func removeLikesView() {
        likesView?.removeFromSuperview()
        likesView = nil
    }
}
