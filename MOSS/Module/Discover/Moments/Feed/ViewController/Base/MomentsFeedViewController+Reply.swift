//
//  MomentsFeedViewController+Reply.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

extension MomentsFeedViewController {
    func showCommentInput(for postModel: MomentsPostModel, indexPath: IndexPath) {
        guard let cell = tableView.cellForRow(at: indexPath) else {
            return
        }
        let postInfo = MomentsPostInputBar.PostInfo(replyFrame: cell.frame,
                                                    postID: postModel.postID)
        inputBar.show(with: postInfo)
    }

    func showReplyCommentInput(for postModel: MomentsPostModel, indexPath: IndexPath, replyModel: MomentsPostReplyModel, replyFrameInCell: CGRect) {
        if replyModel.isSelf {
            deleteReply(for: postModel, replyModel: replyModel)
            return
        }
        guard let cell = tableView.cellForRow(at: indexPath) else {
            return
        }
        // Calculate the position of replyFrame in the tableView
        let replyFrameInTableView = cell.convert(replyFrameInCell, to: tableView)
        let postInfo = MomentsPostInputBar.PostInfo(replyFrame: replyFrameInTableView,
                                                    postID: postModel.postID,
                                                    replyModel: replyModel)
        inputBar.show(with: postInfo)
    }

    func deleteReply(for postModel: MomentsPostModel, replyModel: MomentsPostReplyModel) {
        guard replyModel.isSelf else {
            return
        }
        inputBar.dismiss()
        var sheetConfig = MSSheetConfiguration.default()
        sheetConfig.titleText = "moments_feed_post_delete_my_comment_action_title".localized
        sheetConfig.redButtonText = "universal_delete".localized
        sheetConfig.redButtonAction = { [weak self] in
            guard let self else { return }
            _deleteReply(replyModel: replyModel)
        }
        MSSheet.showSheet(config: sheetConfig)
    }

    private func _deleteReply(replyModel: MomentsPostReplyModel) {
        Task { @MainActor in
            self.beginLoading()
            do {
                try await self.manager?.postOperator.deleteReply(postID: replyModel.postID, replyID: replyModel.replyID)
                self.endLoading()
            } catch {
                self.endLoading()
                error.showApiErrorToast()
            }
        }
    }
}

extension MomentsFeedViewController: MomentsPostInputBarDelegate {
    func inputBarWillShow(_ inputBar: MomentsPostInputBar) {
        guard let replyFrame = inputBar.postInfo?.replyFrame else {
            return
        }
        // Bottom position of the replied post or comment relative to the list
        let cellBottom = replyFrame.maxY
        // Top position of the input
        let inputHeight = inputBar.keyboardHeight + inputBar.keyboardOffset
        let inputTop = SCREEN_HEIGHT - inputHeight
        // Distance to scroll
        let offsetY = cellBottom - inputTop
        if offsetY > 0 {
            let offset = CGPoint(x: tableView.contentOffset.x, y: offsetY)
            tableView.setContentOffset(offset, animated: true)
        }
    }

    func inputBar(_ inputBar: MomentsPostInputBar, didChangeText text: String) {

    }

    func inputBar(_ inputBar: MomentsPostInputBar, didChangeHeight height: CGFloat) {
        let inputHeight = height + MomentsPostBaseUI.Input.inputPaddingTB * 2.0
        UIView.animate(withDuration: 0.25) {
            inputBar.snp.updateConstraints { make in
                make.height.equalTo(inputHeight)
            }
            self.view.layoutIfNeeded()
        }
        inputBar.keyboardOffset = inputHeight
    }

    func inputBar(_ inputBar: MomentsPostInputBar, willSendText text: String) async -> Bool {
        guard let postID = inputBar.postInfo?.postID else {
            return false
        }
        MMILog("Moments feed send reply text postID: \(postID),  replyTo: \(String(describing: inputBar.postInfo?.replyModel))")
        self.beginLoading()
        do {
            try await self.manager?.postOperator.replyPost(
                postID: postID,
                content: text,
                replyID: inputBar.postInfo?.replyModel?.replyID,
                replyPubkey: inputBar.postInfo?.replyModel?.authorPubkey
            )
            self.endLoading()
            return true
        } catch {
            self.endLoading()
            MSAlert.showErrorToast(title: "moments_detail_comment_not_sent".localized)
            return false
        }
    }

    func inputBarDidSendTextSuccess(_ inputBar: MomentsPostInputBar) {
        inputBar.dismiss()
        MSAlert.showDoneToast(title: "moments_feed_post_comment_sent_toast".localized)
    }
}
