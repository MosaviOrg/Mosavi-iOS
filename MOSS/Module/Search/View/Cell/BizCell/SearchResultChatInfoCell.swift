//
//  SearchResultChatInfoCell.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import Foundation
import SnapKit
import SDWebImage

class SearchResultChatInfoCell: SearchResultBizCell {

    var chatName: String?
    var avatarURL: URL?
    override func updateUI() {
        super.updateUI()
        avatarImageView.sd_setImage(with: avatarURL, placeholderImage: .defaultAvatar)
        titleLabel.text = chatName
    }

    // MARK: - Subview

    override func setupSubviews() {
        super.setupSubviews()
        contentView.addSubview(arrowImageView)
        isLastCell = true
    }

    override func buildConstraints() {
        super.buildConstraints()
        let lrPadding = SearchBaseUI.Cell.lrPadding
        arrowImageView.snp.makeConstraints { make in
            make.width.height.equalTo(SearchBaseUI.Cell.iconWH)
            make.right.equalToSuperview().inset(lrPadding)
            make.centerY.equalToSuperview()
        }
        labelView.snp.remakeConstraints { make in
            make.left.equalTo(avatarImageView.snp.right).offset(lrPadding)
            make.right.equalTo(arrowImageView.snp.left).offset(-lrPadding)
            make.centerY.equalTo(avatarImageView)
            make.top.equalTo(titleLabel)
            make.bottom.equalTo(descLabel)
        }
    }

    lazy var arrowImageView: UIImageView = {
        return UIImageView(image: .rightArrow24)
    }()
}
