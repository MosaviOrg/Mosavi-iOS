//
//  MomentsFeedCellDelegate.swift
//  MOSS
//

enum MomentsFeedCellActions {
    case headerPicture
    case changeOverflowState
    /// Reply to a post
    case comment
    /// Reply to a comment within a post
    case replyComment(replyModel: MomentsPostReplyModel, replyFrameInCell: CGRect)
    case like
    case unlike
    case deletePost
    /// Delete a comment
    case deleteComment(replyModel: MomentsPostReplyModel)
    case localPostRetry
    /// Navigate to the detail page
    case pushToPostDetail
    case clickBanner
}

protocol MomentsFeedCellDelegate: AnyObject {
    func handleActions(_ action: MomentsFeedCellActions, from cell: MomentsFeedBaseCell)
}
