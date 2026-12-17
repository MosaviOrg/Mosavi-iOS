//
//  DiscoverTabBaseCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

/// Generic Discover page cell
/// Set the content of iconImageView and titleLabel manually
class DiscoverTabBaseCell: BaseTableViewCell {
    override func setupSubviews() {
        super.setupSubviews()

        contentView.backgroundColor = .bgColorContainer
        highlightedColor = .bgColorContainerActive
        normalColor = .bgColorContainer

        contentView.addSubview(iconImageView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(rightArrowImageView)
    }

    override func buildConstraints() {
        super.buildConstraints()

        iconImageView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(DiscoverTabBaseUI.discoverTabCellMarginLR)
            make.centerY.equalToSuperview()
            make.size.equalTo(20)
        }
        titleLabel.snp.makeConstraints { make in
            make.left.equalTo(iconImageView.snp.right).offset(8)
            make.centerY.equalToSuperview()
        }
        rightArrowImageView.snp.makeConstraints { make in
            make.right.equalToSuperview().offset(-DiscoverTabBaseUI.discoverTabCellMarginLR)
            make.centerY.equalToSuperview()
            make.size.equalTo(24)
        }
    }

    lazy var iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.clipsToBounds = true
        return imageView
    }()

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorSecondary
        return label
    }()

    lazy var rightArrowImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .rightArrow24
        imageView.contentMode = .scaleAspectFit
        imageView.clipsToBounds = true
        return imageView
    }()
}
