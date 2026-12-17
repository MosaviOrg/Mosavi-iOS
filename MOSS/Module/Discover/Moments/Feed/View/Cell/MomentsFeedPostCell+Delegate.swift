//
//  MomentsFeedPostCell+Delegate.swift
//  MOSS
//

import MossKit

extension MomentsFeedPostCell: MomentsPostContentViewDelegate {
    func contentViewOverflowAction(_ contentView: MomentsPostContentView) {
        guard let model else { return }
        model.toggleOverflowState()
        delegate?.handleActions(.changeOverflowState, from: self)
    }

    func contentViewTapAction(_ contentView: MomentsPostContentView) {
        delegate?.handleActions(.pushToPostDetail, from: self)
    }
}

extension MomentsFeedPostCell: MomentsUserModelDelegate {
    func didUpdateUserModel() {
        DispatchQueue.asyncMain { [weak self] in
            self?.updateUI()
        }
    }
}

extension MomentsFeedPostCell: MomentsPostModelDelegate {
    func modelDidUpdated(model: MomentsPostModel) {
        guard model.postID == self.model?.postID else {
            return
        }
        configure(with: model)
    }
}
