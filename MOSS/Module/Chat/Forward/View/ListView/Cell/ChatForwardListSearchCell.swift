//
//  ChatForwardListSearchCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class ChatForwardListSearchCell: BaseTableViewCell {
    override func setupSubviews() {
        contentView.backgroundColor = .bgColorPage
        contentView.addSubview(searchButton)
    }

    override func buildConstraints() {
        searchButton.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(ChatTabBaseUI.Search.padding)
            make.right.equalToSuperview().inset(ChatTabBaseUI.Search.padding)
            make.height.equalTo(ChatTabBaseUI.Search.height)
            make.centerY.equalToSuperview()
        }
    }

    lazy var searchButton: UIButton = {
        var config = UIButton.Configuration.plain()
        config.image = .contactSearch24
        config.imagePadding = 4.0
        config.imagePlacement = .leading
        let attributes = AttributeContainer([
            .font: UIFont.pingFangSemibold(ofSize: .titleMedium),
            .foregroundColor: UIColor.textColorSelect])
        config.attributedTitle = AttributedString("universal_search".localized, attributes: attributes)
        let button = UIButton(configuration: config)
        button.layer.cornerRadius = 4.0
        button.layer.masksToBounds = true
        button.backgroundColor = .bgColorContainer
        button.isUserInteractionEnabled = false
        return button
    }()
}
