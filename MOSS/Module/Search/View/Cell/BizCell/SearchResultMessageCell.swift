//
//  SearchResultMessageCell.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit

class SearchResultMessageCell: SearchResultBizCell {

    var messageModel: SearchMessageModel? {
        return baseModel as? SearchMessageModel
    }

    override func updateUI() {
        super.updateUI()

        descLabel.font = SEARCH_DESC_FONT
        descLabel.textColor = .textColorPlaceholder
        descLabel.text = messageModel?.descText
        descLabel.attributedText = messageModel?.descAttributeText

        timeLabel.text = messageModel?.timeText
    }

    override func setupSubviews() {
        super.setupSubviews()
        labelView.addSubview(timeLabel)
    }

    override func buildConstraints() {
        super.buildConstraints()
        timeLabel.snp.makeConstraints { make in
            make.right.top.equalToSuperview()
        }
        titleLabel.snp.remakeConstraints { make in
            make.left.top.equalToSuperview()
            make.right.equalTo(timeLabel.snp.left)
        }
        descLabel.snp.remakeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(4.0)
            make.left.bottom.right.equalToSuperview()
        }
    }

    lazy var timeLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodySmall)
        label.textColor = .textColorDisabled
        label.textAlignment = .right
        label.numberOfLines = 1
        return label
    }()
}
