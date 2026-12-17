//
//  ProfileSettingsBaseCell.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit

class ProfileSettingsBaseCell: BaseTableViewCell {

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        normalColor = .bgColorContainer
        highlightedColor = .bgColorContainerActive
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var cellType: ProfileSettingsCellType? {
        didSet {
            if let cellType {
                titleLabel.text = cellType.cellTitle
                separatorLine.isHidden = cellType != .block
            }
        }
    }

    // MARK: UI
    override func setupSubviews() {
        contentView.addSubview(titleLabel)
        contentView.addSubview(arrowIcon)
        contentView.addSubview(separatorLine)
    }

    override func buildConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(ProfileSettingsBaseUI.contentLROffset)
            make.centerY.equalToSuperview()
        }
        arrowIcon.snp.makeConstraints { make in
            make.right.equalToSuperview().inset(ProfileSettingsBaseUI.contentLROffset)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(ProfileSettingsBaseUI.arrowIconWH)
        }
        separatorLine.snp.makeConstraints { make in
            make.left.equalTo(titleLabel)
            make.bottom.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorPrimary
        return label
    }()
    lazy var arrowIcon: UIImageView = {
        return UIImageView(image: .rightArrow24)
    }()
}
