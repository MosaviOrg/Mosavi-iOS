//
//  SearchResultPubkeyCell.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit

class SearchResultPubkeyCell: SearchResultBizCell {

    var pubkey: String?

    override func updateUI() {
        super.updateUI()
        avatarImageView.image = .contactAddSearch
        let text = "search_no_result_search_pubkey".localized + ": " + (pubkey ?? "")
        titleLabel.text = text
    }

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
