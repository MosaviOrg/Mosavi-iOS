//
//  ChatAdminListMemberCell.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossKit
import SnapKit

class ChatAdminListMemberCell: BaseTableViewCell {

    var adminInfo: ChatAdminListMemberInfo? {
        didSet {
            updateUI()
        }
    }

    var showRemove: Bool = false {
        didSet {
            updateUI()
        }
    }

    var removeButtonActionBlock: ((ChatAdminListMemberInfo?) -> Void)?

    var showsTopSeparatorLine: Bool = false {
        didSet {
            topSeparatorLine.isHidden = !showsTopSeparatorLine
        }
    }

    private func updateUI() {
        avatarImageView.avatarURL = adminInfo?.avatarUrl
        nameLabel.text = adminInfo?.name
        if showRemove {
            removeButton.isHidden = false
            nameLabel.snp.remakeConstraints { make in
                make.left.equalTo(avatarImageView.snp.right).offset(16.0)
                make.centerY.equalToSuperview()
                make.right.equalTo(removeButton.snp.left).offset(-16.0)
            }
        } else {
            removeButton.isHidden = true
            nameLabel.snp.remakeConstraints { make in
                make.left.equalTo(avatarImageView.snp.right).offset(16.0)
                make.centerY.equalToSuperview()
                make.right.equalToSuperview().offset(-16.0)
            }
        }
    }

    override func setupSubviews() {
        contentView.addSubview(avatarImageView)
        contentView.addSubview(nameLabel)
        contentView.addSubview(removeButton)
        contentView.addSubview(topSeparatorLine)
        contentView.addSubview(separatorLine)
    }

    override func buildConstraints() {
        avatarImageView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(16.0)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(38.0)
        }
        nameLabel.snp.makeConstraints { make in
            make.left.equalTo(avatarImageView.snp.right).offset(16.0)
            make.centerY.equalToSuperview()
        }
        removeButton.sizeToFit()
        removeButton.snp.makeConstraints { make in
            make.right.equalToSuperview().offset(-16.0)
            make.centerY.equalToSuperview()
            make.width.equalTo(removeButton.width)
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

    private lazy var avatarImageView: AvatarView = {
        return AvatarView()
    }()

    private lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorSecondary
        label.textAlignment = .left
        return label
    }()

    private lazy var removeButton: CustomButton = {
        let button = CustomButton()
        button.titleFont = .pingFangRegular(ofSize: .bodyMedium)
        button.titleColor = .textColorMoments
        button.titleText = "group_manage_admin_remove_btn".localized
        button.isHidden = true
        button.addActionBlock { [weak self] _ in
            guard let self else { return }
            removeButtonActionBlock?(adminInfo)
        }
        return button
    }()

    private lazy var topSeparatorLine: UIView = {
        let view = UIView()
        view.backgroundColor = .componentStroke
        view.isHidden = true
        return view
    }()
}
