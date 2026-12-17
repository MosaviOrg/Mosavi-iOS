//
//  MomentsFeedReplyShowMoreCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class MomentsFeedReplyShowMoreCell: BaseTableViewCell {
    static var cellHeight: CGFloat {
        return MomentsPostBaseUI.Reply.viewAllRepliesHeight
    }
    var tapAction: (() -> Void)?

    override func setupSubviews() {
        super.setupSubviews()
        separatorLine.backgroundColor = .componentStroke
        contentView.addSubview(showMoreButton)
        contentView.addSubview(separatorLine)
    }

    override func buildConstraints() {
        super.buildConstraints()
        showMoreButton.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        separatorLine.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(showMoreButton.snp.top)
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    lazy var showMoreButton: VariantButton = {
        let button = VariantButton(.gray)
        button.layer.cornerRadius = 0
        button.titleLabel?.font = .pingFangRegular(ofSize: .bodyMedium)
        button.setTitle("moments_feed_post_comment_view_more".localized, for: .normal)
        button.addActionBlock { [weak self] _ in
            self?.tapAction?()
        }
        return button
    }()
}
