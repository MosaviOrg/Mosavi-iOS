//
//  MomentsDetailViewController+Delegate.swift
//  MOSS
//

import MossClientUI
import SnapKit
import MossKit

extension MomentsDetailViewController: MomentsDetailCellDelegate {
    func momentsDetailCellAction(_ action: MomentsDetailCellActions,
                                 cell: MomentsDetailCellProtocol) {
        MMILog("MomentsDetailCellActions: \(action)")
        switch action {
        case .comment:
            showCommentInput()
        case .like:
            let actionView = (cell as? MomentsDetailActionCell)?.actionView
            likePost(actionView: actionView)
        case .unlike:
            unlikePost()
        case .deletePost:
            deletePost()
        case .tapReply(let replyModel):
            tapReply(replyModel: replyModel)
        }
    }
}

extension MomentsDetailViewController: MomentsPostInputBarDelegate {
    func inputBarWillShow(_ inputBar: MomentsPostInputBar) {
        UIView.animate(withDuration: 0.25) { [weak self] in
            guard let self else { return }
            self.adjustListViewBottom()
            self.view.layoutIfNeeded()
        } completion: { [weak self] _ in
            guard let self else { return }
            // Scroll the list to the bottom
            scrollToBottom()
        }
    }

    func inputBarWillDismiss(_ inputBar: MomentsPostInputBar) {
        // If there is no input, clear the reply info
        if inputBar.isEmpty {
            inputBar.postInfo = nil
        }
        UIView.animate(withDuration: 0.25) { [weak self] in
            guard let self else { return }
            self.adjustListViewBottom()
            self.view.layoutIfNeeded()
        }
    }

    func inputBar(_ inputBar: MomentsPostInputBar, didChangeText text: String) {

    }

    func inputBar(_ inputBar: MomentsPostInputBar, didChangeHeight height: CGFloat) {
        UIView.animate(withDuration: 0.25) {
            let inputHeight = height + MomentsPostBaseUI.Input.inputPaddingTB * 2.0
            inputBar.snp.updateConstraints { make in
                make.height.equalTo(inputHeight)
            }
            self.inputBarHeight = inputHeight
            self.adjustListViewBottom()
            self.view.layoutIfNeeded()
        } completion: { [weak self] _ in
            guard let self else { return }
            // Scroll the list to the bottom
            scrollToBottom()
        }
    }

    func inputBar(_ inputBar: MomentsPostInputBar, willSendText text: String) async -> Bool {
        MMILog("Moments detail send reply text postID: \(viewModel.postID) replyID: \(String(describing: inputBar.postInfo?.replyModel?.replyID))")
        self.beginLoading()
        do {
            try await viewModel.postOperator?.replyPost(
                postID: viewModel.postID,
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
        MSAlert.showDoneToast(title: "moments_feed_post_comment_sent_toast".localized)
        scrollToBottom(afterDelay: true)
    }
}
