//
//  MomentsFeedPostCell+Reply.swift
//  MOSS
//

import MossKit
import SnapKit

extension MomentsFeedPostCell {
    func updateReplyView() {
        guard let model, model.replyModels.count > 0 else {
            likesView?.showSeparatorLine(false)
            hiddenReplyView()
            return
        }
        appendReplyViewIfNeeded()
        updateReplyConstraints()
        //  Show the divider in the likes view
        likesView?.showSeparatorLine(true)
        showReplyView()
        replyView?.updateUI(with: model)
    }

    private func updateReplyConstraints() {
        guard let model, model.replyModels.count > 0 else { return }

        replyView?.snp.remakeConstraints { make in
            if let likesView {
                // If there is a likes view, sit right below it
                make.top.equalTo(likesView.snp.bottom)
            } else {
                make.top.equalTo(actionView.snp.bottom).offset(MomentsPostBaseUI.commonPadding)
            }

            make.left.equalToSuperview().inset(MomentsPostBaseUI.Feed.contentPaddingL)
            make.right.equalToSuperview().inset(MomentsPostBaseUI.Feed.containerPaddingLR)
            make.height.equalTo(model.layout.replyHeight)
        }
    }

    private func appendReplyViewIfNeeded() {
        guard self.replyView == nil, let model else { return }
        let replyModels = model.replyModels
        if replyModels.count == 0 { return }

        let replyView = MomentsFeedReplyTableView(with: model)
        replyView.replyDelegate = self

        self.replyView = replyView

        contentView.addSubview(replyView)
    }

    private func hiddenReplyView() {
        replyView?.isHidden = true
    }

    private func showReplyView() {
        replyView?.isHidden = false
    }
}

extension MomentsFeedPostCell: MomentsFeedReplyTableViewDelegate {
    func feedReplyTableView(_ tableView: MomentsFeedReplyTableView, didSelectRowAt indexPath: IndexPath) {
        let replyCell = tableView.cellForRow(at: indexPath)
        let replyModel = model?.replyModels.value(of: indexPath.item)
        if let replyCell, let replyModel {
            // Calculate the position of the reply within the whole cell
            let replyCellFrameInCell = replyCell.convert(replyCell.bounds, to: self)
            let action = MomentsFeedCellActions.replyComment(
                replyModel: replyModel,
                replyFrameInCell: replyCellFrameInCell
            )
            delegate?.handleActions(action, from: self)
        }
    }

    func feedReplyTableView(_ tableView: MomentsFeedReplyTableView, didDeleteRowAt indexPath: IndexPath) {
        let replyModel = model?.replyModels.value(of: indexPath.item)
        if let replyModel {
            let action = MomentsFeedCellActions.deleteComment(replyModel: replyModel)
            delegate?.handleActions(action, from: self)
        }
    }

    func feedReplyTableView(_ tableView: MomentsFeedReplyTableView, didShowMoreReply model: MomentsPostModel) {
        delegate?.handleActions(.pushToPostDetail, from: self)
    }
}
