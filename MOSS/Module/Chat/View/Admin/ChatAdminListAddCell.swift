//
//  ChatAdminListAddCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class ChatAdminListAddCell: BaseTableViewCell {

    var showsTopSeparatorLine: Bool = false {
        didSet {
            topSeparatorLine.isHidden = !showsTopSeparatorLine
        }
    }

    var state: ChatAdminListManagementState = .editable {
        didSet {
            updateState()
        }
    }

    override func setupSubviews() {
        contentView.addSubview(addImageView)
        contentView.addSubview(addLabel)
        contentView.addSubview(topSeparatorLine)
        contentView.addSubview(separatorLine)
        updateState()
    }

    override func buildConstraints() {
        addImageView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(24.0)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(24.0)
        }
        addLabel.snp.makeConstraints { make in
            make.left.equalTo(addImageView.snp.right).offset(22.0)
            make.right.lessThanOrEqualToSuperview().offset(-24.0)
            make.centerY.equalToSuperview()
        }
        separatorLine.snp.makeConstraints { make in
            make.left.bottom.right.equalToSuperview()
            make.height.equalTo(1.0)
        }
        topSeparatorLine.snp.makeConstraints { make in
            make.left.top.right.equalToSuperview()
            make.height.equalTo(1.0)
        }
    }

    private func updateState() {
        addImageView.image = UIImage.contactNavigationAdd.withRenderingMode(.alwaysTemplate)
        switch state {
        case .readOnly:
            addImageView.tintColor = .textColorSecondary
            addLabel.textColor = .textColorSecondary
            addLabel.text = nil
        case .editable:
            addImageView.tintColor = .textColorSecondary
            addLabel.textColor = .textColorSecondary
            addLabel.text = "group_manage_admin_add_member".localized
        case .addLimitReached(let maxCount):
            addImageView.tintColor = .textColorDisabled
            addLabel.textColor = .textColorDisabled
            addLabel.text = "channel_profile_manage_admin_limit_reached_tip".localizedFormat("\(maxCount)")
        }
    }

    lazy var addImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .center
        return imageView
    }()

    lazy var addLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        return label
    }()

    private lazy var topSeparatorLine: UIView = {
        let view = UIView()
        view.backgroundColor = .componentStroke
        view.isHidden = true
        return view
    }()
}
