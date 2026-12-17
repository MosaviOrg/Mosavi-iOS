//
//  SearchResultBizCell.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit
import SDWebImage

class SearchResultBizCell: BaseTableViewCell {
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        normalColor = .bgColorContainer
        highlightedColor = .bgColorContainerActive
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var baseModel: SearchBaseModel?
    var isLastCell: Bool = false {
        didSet {
            separatorLine.isHidden = isLastCell
        }
    }

    func updateUI() {
        if baseModel?.chatType == .group {
            avatarImageView.sd_setImage(with: baseModel?.avatarURL, placeholderImage: .defaultGroupAvatar)
        } else if baseModel?.chatType == .channel {
            avatarImageView.sd_setImage(with: baseModel?.avatarURL, placeholderImage: .defaultChannelAvatar)
        } else {
            avatarImageView.sd_setImage(with: baseModel?.avatarURL, placeholderImage: .defaultAvatar)
        }
        titleLabel.text = baseModel?.chatName
    }

    override func setupSubviews() {
        contentView.addSubview(avatarImageView)
        contentView.addSubview(separatorLine)
        contentView.addSubview(labelView)
        labelView.addSubview(titleLabel)
        labelView.addSubview(descLabel)
    }

    override func buildConstraints() {
        let lrPadding = SearchBaseUI.Cell.lrPadding
        avatarImageView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(lrPadding)
            make.width.height.equalTo(SearchBaseUI.Cell.avatarWH)
            make.centerY.equalToSuperview()
        }
        labelView.snp.makeConstraints { make in
            make.left.equalTo(avatarImageView.snp.right).offset(lrPadding)
            make.right.equalToSuperview().inset(lrPadding)
            make.centerY.equalTo(avatarImageView)
            make.top.equalTo(titleLabel)
            make.bottom.equalTo(descLabel)
        }
        titleLabel.snp.makeConstraints { make in
            make.left.top.right.equalToSuperview()
        }
        descLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom)
            make.left.bottom.right.equalToSuperview()
        }
        separatorLine.snp.makeConstraints { make in
            make.left.equalTo(labelView)
            make.bottom.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    lazy var avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.layer.cornerRadius = 4.0
        imageView.layer.masksToBounds = true
        return imageView
    }()

    lazy var labelView: UIView = {
        return UIView()
    }()

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = SEARCH_TITLE_FONT
        label.textColor = .textColorPrimary
        label.numberOfLines = 1
        return label
    }()

    lazy var descLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textColor = .textColorPrimary
        label.numberOfLines = 1
        return label
    }()
}
