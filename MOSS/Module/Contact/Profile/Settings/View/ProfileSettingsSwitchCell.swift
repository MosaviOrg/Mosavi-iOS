//
//  ProfileSettingsSwitchCell.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit

class ProfileSettingsSwitchCell: ProfileSettingsBaseCell {

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        highlightedColor = nil
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var switchActionBlock: ((Bool) -> Void)?
    @objc private func switchButtonAction(_ sender: UISwitch) {
        switchActionBlock?(sender.isOn)
    }

    override func setupSubviews() {
        super.setupSubviews()
        arrowIcon.isHidden = true
        contentView.addSubview(switchButton)
    }

    override func buildConstraints() {
        super.buildConstraints()
        switchButton.snp.makeConstraints { make in
            make.right.equalToSuperview().inset(ProfileSettingsBaseUI.contentLROffset)
            make.centerY.equalToSuperview()
        }
    }

    lazy var switchButton: UISwitch = {
        let button = UISwitch()
        button.addTarget(self, action: #selector(switchButtonAction(_:)), for: .valueChanged)
        return button
    }()
}
