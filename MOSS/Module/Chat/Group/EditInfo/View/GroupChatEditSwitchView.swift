//
//  GroupChatEditSwitchView.swift
//  MOSS
//

import MossClientUI
import SnapKit

protocol GroupChatEditSwitchViewDelegate: AnyObject {
    func editSwitchDidChanged(isOn: Bool)
}

class GroupChatEditSwitchView: BaseView {

    weak var delegate: GroupChatEditSwitchViewDelegate?

    override func setupSubviews() {
        addSubview(titleLabel)
        addSubview(descLabel)
        addSubview(editSwitch)
        addSubview(bottomLine)
    }

    override func buildConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(12.0)
            make.left.equalToSuperview().offset(5.0)
            make.height.equalTo(20.0)
        }
        descLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(8.0)
            make.left.equalTo(titleLabel)
            make.right.equalTo(editSwitch.snp.left).offset(-8.0)
            make.bottom.equalToSuperview().offset(-12.0)
        }
        editSwitch.snp.makeConstraints { make in
            make.right.equalToSuperview()
            make.centerY.equalToSuperview()
            make.width.equalTo(54.0)
            make.height.equalTo(34.0)
        }
        bottomLine.snp.makeConstraints { make in
            make.left.right.bottom.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    @objc private func editSwitchAction(sender: UISwitch) {
        delegate?.editSwitchDidChanged(isOn: sender.isOn)
    }

    // MARK: Subview

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorPrimary
        label.text = "group_manage_group_allow_sharing".localized
        return label
    }()

    lazy var descLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 0
        label.font = .pingFangRegular(ofSize: .titleSmall)
        label.textColor = .textColorPlaceholder
        label.text = "group_manage_sharing_desc".localized
        return label
    }()

    lazy var editSwitch: UISwitch = {
        let _switch = UISwitch()
        _switch.addTarget(self, action: #selector(editSwitchAction(sender:)), for: .touchUpInside)
        return _switch
    }()

    lazy var bottomLine: UIView = {
        let view = UIView()
        view.backgroundColor = .componentStroke
        return view
    }()
}
