//
//  MomentsMessageReplyCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit
import YYText

class MomentsMessageReplyCell: MomentsMessageBaseCell {
    func updateUI(with model: MomentsMessageReplyModel) {
        super.updateUI(with: model)
        if contentLabel.attributedText != model.attributedText {
            contentLabel.attributedText = model.attributedText
        }
    }

    override func setupSubviews() {
        super.setupSubviews()
        containerView.addSubview(contentLabel)
    }

    override func buildConstraints() {
        super.buildConstraints()
        contentLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    lazy var contentLabel: YYLabel = {
        let label = YYLabel()
        label.numberOfLines = 2
        label.lineBreakMode = .byTruncatingTail
        label.textVerticalAlignment = .top
        label.displaysAsynchronously = false

        return label
    }()
}
