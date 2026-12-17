//
//  DarkModeSwitchCell.swift
//  MOSS
//

import UIKit
import SnapKit

class DarkModeSwitchCell: UITableViewCell {

    static let cellIdentifier = DarkModeSwitchCell.self.description()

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
    
    // MARK: Subview
    private func setupSubviews() {
        contentView.addSubview(titleLabel)
        contentView.addSubview(modeSwitch)
    }
    
    private func buildConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(SettingsBaseUI.contentLRPadding)
            make.centerY.equalToSuperview()
        }
        modeSwitch.snp.makeConstraints { make in
            make.right.equalToSuperview().inset(SettingsBaseUI.contentLRPadding)
            make.centerY.equalToSuperview()
        }
    }
    
    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorSecondary
        label.text = "settings_dark_mode_automatic".localized
        return label
    }()
    
    lazy var modeSwitch: UISwitch = {
        let modeSwitch = UISwitch()
        return modeSwitch
    }()
}
