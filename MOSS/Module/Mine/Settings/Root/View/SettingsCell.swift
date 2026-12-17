//
//  SettingsCell.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit

class SettingsCell: BaseTableViewCell {

    var cellType: SettingsCellType! {
        didSet {
            leftLabel.text = cellType.title
            leftLabel.textAlignment = cellType.titleAlignment
            leftLabel.textColor = cellType.titleColor
            rightLabel.text = cellType.desc
            rightArrow.isHidden = cellType.hiddenArrow
            separatorLine.isHidden = cellType.hiddenSeparator
        }
    }
    
    var rightTitle: String? {
        didSet {
            rightLabel.text = rightTitle
        }
    }
    
    // MARK: Init
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        normalColor = .bgColorContainer
        highlightedColor = .bgColorContainerActive
        selectionStyle = .none
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func setupSubviews() {
        contentView.addSubview(leftLabel)
        contentView.addSubview(rightLabel)
        contentView.addSubview(rightArrow)
        contentView.addSubview(separatorLine)
    }
    
    override func buildConstraints() {
        leftLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(SettingsBaseUI.contentLRPadding)
            make.right.equalToSuperview().inset(SettingsBaseUI.contentLRPadding)
            make.centerY.equalToSuperview()
        }
        rightArrow.snp.makeConstraints { make in
            make.right.equalToSuperview().inset(SettingsBaseUI.contentLRPadding)
            make.width.height.equalTo(SettingsBaseUI.iconWH)
            make.centerY.equalToSuperview()
        }
        rightLabel.snp.makeConstraints { make in
//            make.left.equalTo(leftLabel.snp.right).offset(8)
            make.right.equalTo(rightArrow.snp.left).offset(-8)
            make.centerY.equalToSuperview()
        }
        separatorLine.snp.makeConstraints { make in
            make.left.equalTo(leftLabel)
            make.bottom.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }
    
    // MARK: Subviews
    private lazy var leftLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorPrimary
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        return label
    }()
    private lazy var rightLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .titleMedium)
        label.textColor = .textColorPlaceholder
        label.textAlignment = .right
        return label
    }()
    private lazy var rightArrow: UIImageView = {
        return UIImageView(image: .rightArrow24)
    }()
}
