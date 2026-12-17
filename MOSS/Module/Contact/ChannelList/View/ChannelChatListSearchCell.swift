//
//  ChannelChatListSearchCell.swift
//  MOSS
//

import MossClientUI
import Foundation
import MossKit
import SnapKit

class ChannelChatListSearchCell: BaseTableViewCell {
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorPage
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setupSubviews() {
        contentView.addSubview(searchButton)
    }

    override func buildConstraints() {
        searchButton.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(ChannelChatListBaseUI.searchLRPadding)
            make.right.equalToSuperview().inset(ChannelChatListBaseUI.searchLRPadding)
            make.height.equalTo(ChannelChatListBaseUI.searchHeight)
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
            .foregroundColor: UIColor.textColorSelect
        ])
        config.attributedTitle = AttributedString("universal_search".localized, attributes: attributes)
        let button = UIButton(configuration: config)
        button.layer.cornerRadius = 4.0
        button.layer.masksToBounds = true
        button.backgroundColor = .bgColorContainer
        button.isUserInteractionEnabled = false
        return button
    }()
}
