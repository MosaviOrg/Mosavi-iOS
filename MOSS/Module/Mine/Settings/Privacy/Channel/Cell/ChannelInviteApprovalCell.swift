//
//  ChannelInviteApprovalCell.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit

protocol ChannelInviteApprovalCellDelegate: AnyObject {
    func inviteApprovalCellDidChange(isOn: Bool)
}

class ChannelInviteApprovalCell: BaseTableViewCell {

    private enum Layout {
        static let containerHeight = 54.0
        static let horizontalInset = SettingsBaseUI.contentLRPadding
        static let tipTopInset = 8.0
        static let tipBottomInset = 12.0
    }

    weak var delegate: ChannelInviteApprovalCellDelegate?

    var isOn: Bool = true {
        didSet {
            approvalSwitch.isOn = isOn
        }
    }

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        normalColor = .bgColorPage
        highlightedColor = .bgColorPage
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setupSubviews() {
        contentView.addSubview(topContainerView)
        topContainerView.addSubview(titleLabel)
        topContainerView.addSubview(approvalSwitch)
        contentView.addSubview(tipLabel)
    }

    override func buildConstraints() {
        topContainerView.snp.makeConstraints { make in
            make.top.left.right.equalToSuperview()
            make.height.equalTo(Layout.containerHeight)
        }
        titleLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(Layout.horizontalInset)
            make.centerY.equalToSuperview()
            make.right.lessThanOrEqualTo(approvalSwitch.snp.left).offset(-12)
        }
        approvalSwitch.snp.makeConstraints { make in
            make.right.equalToSuperview().inset(Layout.horizontalInset)
            make.centerY.equalTo(titleLabel)
        }
        tipLabel.snp.makeConstraints { make in
            make.top.equalTo(topContainerView.snp.bottom).offset(Layout.tipTopInset)
            make.left.equalToSuperview().offset(Layout.horizontalInset)
            make.right.equalToSuperview().inset(Layout.horizontalInset)
            make.bottom.equalToSuperview().inset(Layout.tipBottomInset)
        }
    }

    @objc
    private func switchChanged(_ sender: UISwitch) {
        delegate?.inviteApprovalCellDidChange(isOn: sender.isOn)
    }

    private lazy var topContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .bgColorContainer
        return view
    }()

    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorPrimary
        label.numberOfLines = 1
        label.setContentCompressionResistancePriority(.required, for: .vertical)
        label.text = "settings_privacy_channel_privacy_invite_to_channel_need_my_approval_label".localized
        return label
    }()

    private lazy var tipLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .titleSmall)
        label.textColor = .textColorPlaceholder
        label.numberOfLines = 0
        label.setContentCompressionResistancePriority(.required, for: .vertical)
        label.text = "settings_privacy_channel_privacy_invite_to_channel_need_my_approval_desc".localized
        return label
    }()

    private lazy var approvalSwitch: UISwitch = {
        let view = UISwitch()
        view.addTarget(self, action: #selector(switchChanged(_:)), for: .valueChanged)
        return view
    }()
}
