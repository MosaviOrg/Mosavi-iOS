//
//  MomentsDetailReplyCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class MomentsDetailReplyCell: BaseTableViewCell, MomentsDetailCellProtocol {
    weak var delegate: MomentsDetailCellDelegate?

    func configure(with model: MomentsPostModel?) {
        replyView.replyModels = model?.replyModels ?? []
    }

    override func setupSubviews() {
        contentView.addSubview(replyView)
    }

    override func buildConstraints() {
        replyView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.left.equalToSuperview().offset(MomentsPostBaseUI.Detail.containerPaddingLR)
            make.right.equalToSuperview().offset(-MomentsPostBaseUI.Detail.containerPaddingLR)
            make.bottom.equalToSuperview()
        }
    }

    lazy var replyView: MomentsDetailReplyListView = {
        let view = MomentsDetailReplyListView()
        view.didSelectReplyAction = { [weak self] replyModel in
            guard let self else { return }
            let action = MomentsDetailCellActions.tapReply(replyModel)
            delegate?.momentsDetailCellAction(action, cell: self)
        }
        return view
    }()
}
