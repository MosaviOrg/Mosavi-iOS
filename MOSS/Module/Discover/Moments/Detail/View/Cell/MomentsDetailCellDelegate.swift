//
//  MomentsDetailCellDelegate.swift
//  MOSS
//

enum MomentsDetailCellActions {
    case comment
    case like
    case unlike
    case deletePost
    case tapReply(MomentsPostReplyModel)
}

protocol MomentsDetailCellProtocol {
    var delegate: MomentsDetailCellDelegate? { get set }
    func configure(with model: MomentsPostModel?)
}

protocol MomentsDetailCellDelegate: AnyObject {
    func momentsDetailCellAction(_ action: MomentsDetailCellActions,
                                 cell: MomentsDetailCellProtocol)
}
