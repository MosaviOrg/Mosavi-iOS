//
//  MomentsFeedViewController+Delegate.swift
//  MOSS
//

import MossKit

extension MomentsFeedViewController: MomentsFeedManagerDelegate {

    func momentsFeedManager(_ manager: MomentsFeedManager, didDeletePost postID: String) {
        MMILog("Moments feed didDeletePost: \(postID)")
        reloadData()
    }

    func momentsFeedManager(_ manager: MomentsFeedManager, didUpdatePost postID: String) {
        MMILog("Moments feed didUpdatePost: \(postID)")
        DispatchQueue.asyncMain { [weak self] in
            self?.reloadPostCell(postID: postID)
        }
    }

    func momentsFeedManager(_ manager: MomentsFeedManager, didInsertLocalPost postID: String) {
        MMILog("Moments feed didInsertLocalPost: \(postID)")
        reloadData()
    }

    func momentsFeedManager(_ manager: MomentsFeedManager, didDeleteLocalPost postID: String) {
        MMILog("Moments feed didDeleteLocalPost: \(postID)")
        reloadData()
    }

    func momentsFeedManager(_ manager: MomentsFeedManager, didUpdateLocalPost postID: String) {
        MMILog("Moments feed didUpdateLocalPost: \(postID)")
        reloadData()
    }

    func momentsFeedManager(_ manager: MomentsFeedManager, didPublishLocalPost localPostID: String, postID: String) {
        MMILog("Moments feed didPublishLocalPost: \(localPostID) -> \(postID)")
        reloadData()
    }

    func momentsFeedManager(_ manager: MomentsFeedManager, didUpdateInteraction data: MomentsSubscriber.InteractionData?) {
        reloadData()
    }
}

extension MomentsFeedViewController: MomentsFeedCellDelegate {

    func handleActions(_ action: MomentsFeedCellActions, from cell: MomentsFeedBaseCell) {
        if let postCell = cell as? MomentsFeedPostCell {
            handleActions(action, from: postCell)
        } else if let headerCell = cell as? MomentsFeedHeaderCell {
            handleActions(action, from: headerCell)
        } else if let bannerCell = cell as? MomentsFeedBannerCell {
            handleActions(action, from: bannerCell)
        }
    }

    func handleActions(_ action: MomentsFeedCellActions, from cell: MomentsFeedHeaderCell) {
        MMILog("MomentsFeed handleActions: \(action) from HeaderCell")
        switch action {
        case .headerPicture:
            enterPicturePreview(cell: cell)
        default:
            break
        }
    }

    func handleActions(_ action: MomentsFeedCellActions, from cell: MomentsFeedPostCell) {
        guard let postModel = cell.model,
              let indexPath = tableView.indexPath(for: cell) else {
            return
        }
        MMILog("MomentsFeed handleActions: \(action) at \(indexPath), postModel id: \(postModel.postID)")

        switch action {
        case .changeOverflowState:
            reloadPostCell(at: indexPath)
        case .comment:
            if UIDevice.isMac {
                didSelectPost(model: postModel)
            } else {
                showCommentInput(for: postModel, indexPath: indexPath)
            }
        case .replyComment(let replyModel, let replyFrameInCell):
            if UIDevice.isMac {
                didSelectPost(model: postModel)
            } else {
                showReplyCommentInput(for: postModel, indexPath: indexPath, replyModel: replyModel, replyFrameInCell: replyFrameInCell)
            }
        case .like:
            likePost(postModel: postModel, indexPath: indexPath, actionView: cell.actionView)
        case .unlike:
            unlikePost(postModel: postModel, indexPath: indexPath)
        case .deletePost:
            deletePost(postModel: postModel)
        case .deleteComment(let replyModel):
            deleteReply(for: postModel, replyModel: replyModel)
        case .localPostRetry:
            momentsPublishService?.retryPublish(localPostID: postModel.postID)
        case .pushToPostDetail:
            didSelectPost(model: postModel)
        default:
            break
        }
    }

    func handleActions(_ action: MomentsFeedCellActions, from cell: MomentsFeedBannerCell) {
        switch action {
        case .clickBanner:
            // push to message vc
            let messageVC = MomentsMessageViewController(config: MomentsMessageViewController.Configuration(type: .new))
            navigationController?.pushViewController(messageVC, animated: true)
        default:
            break
        }
    }
}
