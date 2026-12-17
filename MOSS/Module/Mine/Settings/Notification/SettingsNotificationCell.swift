//
//  SettingsNotificationCell.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit

class SettingsNotificationCell: BaseTableViewCell {
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorContainer
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    weak var delegate: SettingsNotificationCellDelegate?
    var isOn: Bool = true
    var cellType: SettingsNotificationCellType = .systemNotification
    var isSwitchOn: Bool = true

    func updateUI() {
        if cellType == .header || cellType == .footer {
            contentView.backgroundColor = .bgColorPage
            leftLabel.isHidden = true
        } else {
            contentView.backgroundColor = .bgColorContainer
            leftLabel.isHidden = false
        }
        leftLabel.text = cellType.cellText

        headerLabel.isHidden = cellType != .header
        headerLabel.text = cellType.cellText

        footerLabel.isHidden = cellType != .footer
        footerLabel.text = cellType.cellText

        rightArrow.isHidden = cellType != .systemNotification
        modeSwitch.isHidden = cellType != .showPreviewText
        modeSwitch.isOn = isSwitchOn
        separatorLine.isHidden = !(isOn && cellType == .systemNotification)
    }

    // MARK: Action
    @objc private func modeSwitchAction(_ sender: UISwitch) {
        delegate?.cellSwitchDidChanged(cell: self, isOn: sender.isOn)
    }

    // MARK: UI
    override func setupSubviews() {
        contentView.addSubview(leftLabel)
        contentView.addSubview(rightArrow)
        contentView.addSubview(modeSwitch)
        contentView.addSubview(separatorLine)
        contentView.addSubview(headerLabel)
        contentView.addSubview(footerLabel)
    }

    override func buildConstraints() {
        leftLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(SettingsBaseUI.contentLRPadding)
            make.right.equalToSuperview().inset(SettingsBaseUI.contentLRPadding)
            make.centerY.equalToSuperview()
        }
        modeSwitch.snp.makeConstraints { make in
            make.right.equalToSuperview().inset(SettingsBaseUI.contentLRPadding)
            make.centerY.equalToSuperview()
        }
        rightArrow.snp.makeConstraints { make in
            make.right.equalToSuperview().inset(SettingsBaseUI.contentLRPadding)
            make.width.height.equalTo(SettingsBaseUI.iconWH)
            make.centerY.equalToSuperview()
        }
        separatorLine.snp.makeConstraints { make in
            make.left.equalTo(leftLabel)
            make.bottom.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
        headerLabel.snp.makeConstraints { make in
            make.left.equalTo(leftLabel)
            make.bottom.equalToSuperview().inset(8)
        }
        footerLabel.snp.makeConstraints { make in
            make.left.right.equalTo(leftLabel)
            make.height.equalToSuperview()
            make.top.equalToSuperview()
        }
    }

    private lazy var leftLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorPrimary
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        return label
    }()

    private lazy var rightArrow: UIImageView = {
        return UIImageView(image: .rightArrow24)
    }()

    private lazy var modeSwitch: UISwitch = {
        let modeSwitch = UISwitch()
        modeSwitch.addTarget(self, action: #selector(modeSwitchAction(_:)), for: .valueChanged)
        return modeSwitch
    }()

    lazy var headerLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleSmall)
        label.textColor = .textColorPlaceholder
        return label
    }()

    lazy var footerLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .titleSmall)
        label.textColor = .textColorPlaceholder
        label.numberOfLines = 0
        label.textAlignment = .left
        return label
    }()
}
