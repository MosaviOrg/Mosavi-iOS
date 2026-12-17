//
//  SettingsRelayAddCell.swift
//  MOSS
//

import UIKit
import SnapKit

class SettingsRelayAddCell: UITableViewCell {
    static let cellIdentifier = SettingsRelayAddCell.self.description()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorContainer
        selectionStyle = .none
        setupSubviews()
        buildConstraints()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupSubviews() {
        contentView.addSubview(leftIcon)
        contentView.addSubview(titleLabel)
        contentView.addSubview(rightIcon)
    }
    
    private func buildConstraints() {
        leftIcon.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(SettingsRelayBaseUI.LRPadding)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(SettingsRelayBaseUI.IconWH)
        }
        titleLabel.snp.makeConstraints { make in
            make.left.equalTo(leftIcon.snp.right).offset(16)
            make.centerY.equalToSuperview()
        }
        rightIcon.snp.makeConstraints { make in
            make.right.equalToSuperview().inset(SettingsRelayBaseUI.LRPadding)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(SettingsRelayBaseUI.IconWH)
        }
    }

    lazy var leftIcon: UIImageView = {
        return UIImageView(image: .settingsRelayAdd)
    }()
    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .textColorPrimary
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.text = "relays_add_relay_button".localized
        return label
    }()
    lazy var rightIcon: UIImageView = {
        return UIImageView(image: .rightArrow24)
    }()
}
