//
//  MomentsDetailViewController+Action.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit
import MossClientNet

extension MomentsDetailViewController {

    @objc func moreButtonAction() {
        let reportItem = MossFWMenuItem(
            title: "report_button".localized,
            icon: .momentsReport,
            action: { [weak self] in
                self?.showReportConfirmAlert()
            }
        )
        MossFWMenu.shared.showMenu(in: self, items: [reportItem])
    }

    func showCommentInput(replyModel: MomentsPostReplyModel? = nil) {
        guard let postModel = viewModel.postModel else {
            return
        }
        let postInfo = MomentsPostInputBar.PostInfo(postID: postModel.postID, replyModel: replyModel)
        inputBar.show(with: postInfo)
    }

    func likePost(actionView: MomentsPostActionView?) {
        guard NetworkTool.isReachability(showToast: true) else {
            return
        }
        guard let postModel = viewModel.postModel else {
            return
        }
        // Refresh like state
        let likeEvent = viewModel.postOperator?.buildPostLikeEvent(postID: postModel.postID)
        if let likeEvent {
            actionView?.playLikeAnimation()
            let entity = PostLikesEntity(postId: postModel.postID,
                                         likeId: likeEvent.id,
                                         authorPubkey: likeEvent.pubkey,
                                         publishedAt: Int(likeEvent.createdAt))
            postModel.appendLikeEntity(entity)
            listView.reloadData()
        }
        // Send the request
        Task { @MainActor in
            do {
                try await viewModel.postOperator?.likePost(postID: postModel.postID)
            } catch {
                MSAlert.showErrorToast(title: "moments_detail_like_not_sent".localized)
            }
        }
    }

    func unlikePost() {
        guard NetworkTool.isReachability(showToast: true) else {
            return
        }
        guard let postModel = viewModel.postModel,
              let selfLikesEntity = postModel.likesModel.selfLikesEntity else {
            return
        }
        // Refresh like state
        postModel.removeLikeEntity(selfLikesEntity.likeId)
        listView.reloadData()
        // Send the request
        Task { @MainActor in
            do {
                try await viewModel.postOperator?.unlikePost(postID: selfLikesEntity.postId, likeID: selfLikesEntity.likeId)
            } catch {
                error.showApiErrorToast()
            }
        }
    }

    func deletePost() {
        guard let postID = viewModel.postModel?.postID else {
            return
        }
        MSAlert.showAlert(
            title: "moments_delete_post_dialog_confirm_content".localized,
            rightActionTitle: "universal_delete".localized,
            rightActionColor: .error6,
            rightHandler: { [weak self] in
                guard let self else { return }
                _deletePost(postID: postID)
           }
        )
    }

    func tapReply(replyModel: MomentsPostReplyModel) {
        if replyModel.isSelf {
            deleteReply(replyModel: replyModel)
            return
        }
        showCommentInput(replyModel: replyModel)
    }

    func deleteReply(replyModel: MomentsPostReplyModel) {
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

    // MARK: - Private

    private func showReportConfirmAlert() {
        MSAlert.showAlert(
            title: "post_report_confirm_desc".localized,
            rightActionTitle: "report_button".localized,
            rightHandler: { [weak self] in
                self?.reportPost()
            }
        )
    }

    private func reportPost() {
        guard let apiService = viewModel.apiService else {
            return
        }
        Task { @MainActor in
            self.beginLoading()
            do {
                try await apiService.submitSpamMoment(postID: viewModel.postID)
                self.endLoading()
                MMILog("Report moment success")
                MSAlert.showDoneToast(title: "post_report_success_toast".localized)
            } catch {
                self.endLoading()
                MMELog("Report moment error: \(error)")
                error.showApiErrorToast()
            }
        }
    }

    private func _deleteReply(replyModel: MomentsPostReplyModel) {
        Task { @MainActor in
            self.beginLoading()
            do {
                try await viewModel.postOperator?.deleteReply(postID: replyModel.postID, replyID: replyModel.replyID)
            } catch {
                error.showApiErrorToast()
            }
            self.endLoading()
        }
    }

    private func _deletePost(postID: String) {
        if viewModel.postModel?.isLocalPost == true {
            return
        }
        Task { @MainActor in
            self.beginLoading()
            do {
                try await viewModel.postOperator?.deletePost(postID: postID)
                self.endLoading()
            } catch {
                self.endLoading()
                error.showApiErrorToast()
            }
        }
    }
}
