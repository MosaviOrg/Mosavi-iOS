//
//  MomentsFeedViewController+Action.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossClientNet
import MossKit
import MossNostrKit

extension MomentsFeedViewController {
    @objc func cameraButtonTapped() {
        MMILog("MomentsFeed cameraButtonTapped")
    }

    func didSelectPost(model: MomentsPostModel) {
        if model.isLocalPost {
            return
        }
        let config = MomentsDetailViewController.Configuration(
            postID: model.postID,
            postModel: model
        )
        let detailVC = MomentsDetailViewController(config: config)
        navigationController?.pushViewController(detailVC, animated: true)
    }

    func enterPicturePreview(cell: MomentsFeedHeaderCell) {
        let imagePreviewVC = ImageEditPreviewViewController(
            pictureURL: nil,
            defaultImage: cell.backImageView.image ?? .momentsDefaultBack,
            targetImageSize: .momentsBackground
        )
        imagePreviewVC.finishBlock = { [weak self, weak imagePreviewVC] image in
            guard let self else { return }
            guard let imagePreviewVC else { return }
            updateHeaderPicture(previewVC: imagePreviewVC, image: image)
        }
        imagePreviewVC.disableEdit = AccountServiceInstance()?.loginPubkey != momentsPubkey
        navigationController?.pushViewController(imagePreviewVC, animated: true)
    }

    func likePost(postModel: MomentsPostModel, indexPath: IndexPath, actionView: MomentsPostActionView) {
        guard NetworkTool.isReachability(showToast: true) else {
            return
        }
        // Refresh like state
        let likeEvent = manager?.postOperator.buildPostLikeEvent(postID: postModel.postID)
        if let likeEvent {
            actionView.playLikeAnimation()
            let entity = PostLikesEntity(postId: postModel.postID,
                                         likeId: likeEvent.id,
                                         authorPubkey: likeEvent.pubkey,
                                         publishedAt: Int(likeEvent.createdAt))
            postModel.appendLikeEntity(entity)
            reloadPostCell(at: indexPath)
        }
        // Send the request
        Task { @MainActor in
            do {
                try await manager?.postOperator.likePost(postID: postModel.postID)
            } catch {
                MSAlert.showErrorToast(title: "moments_detail_like_not_sent".localized)
            }
        }
    }

    func unlikePost(postModel: MomentsPostModel, indexPath: IndexPath) {
        guard NetworkTool.isReachability(showToast: true) else {
            return
        }
        guard let selfLikesEntity = postModel.likesModel.selfLikesEntity else {
            return
        }
        // Refresh like state
        postModel.removeLikeEntity(selfLikesEntity.likeId)
        reloadPostCell(at: indexPath)
        // Send the request
        Task { @MainActor in
            do {
                try await manager?.postOperator.unlikePost(postID: selfLikesEntity.postId, likeID: selfLikesEntity.likeId)
            } catch {
                error.showApiErrorToast()
            }
        }
    }

    func deletePost(postModel: MomentsPostModel) {
        let isLocalPost = postModel.isLocalPost
        var title = "moments_delete_post_dialog_confirm_content".localized
        if isLocalPost {
            title = "moments_detail_delete_failed_post_popup_content".localized
        }
        let postID = postModel.postID
        MSAlert.showAlert(
            title: title,
            rightActionTitle: "universal_delete".localized,
            rightActionColor: .error6,
            rightHandler: { [weak self] in
                guard let self else { return }
                if isLocalPost {
                    momentsPublishService?.deleteLocalPost(localPostID: postID)
                } else {
                    _deletePost(postID: postID)
                }
           }
        )
    }

    private func _deletePost(postID: String) {
        MMILog("MomentsFeed deletePost postID: \(postID)")
        Task { @MainActor in
            self.beginLoading()
            do {
                try await self.manager?.postOperator.deletePost(postID: postID)
                self.endLoading()
            } catch {
                self.endLoading()
                error.showApiErrorToast()
            }
        }
    }
}

extension MomentsFeedViewController: UploadImageService {
    var uploadKeyPair: KeyPair? {
        AccountServiceInstance()?.keyPair
    }

    private func updateHeaderPicture(previewVC: ImageEditPreviewViewController,
                                     image: UIImage) {
        Task { @MainActor in
            previewVC.beginLoading()
            let result = await saveImageAndUpload(image: image)
            switch result {
            case .success(let url):
                MMILog("MomentsFeed updateHeaderPicture upload success: \(url)")
                let updateResult = await momentsService?.updateBackgroundImage(with: url)
                if updateResult == true {
                    MSAlert.showSingleAlert(title: "universal_succeed".localized)
                    previewVC.updateAvatar(avatarImage: image)
                    reloadHeaderCell()
                } else {
                    MSAlert.showToast(title: "upload_crop_failed".localized)
                }
            case .failure(let error):
                MMELog("MomentsFeed updateHeaderPicture upload failed: \(error)")
                MSAlert.showToast(title: "upload_crop_failed".localized)
            }
            previewVC.endLoading()
        }
    }
}
