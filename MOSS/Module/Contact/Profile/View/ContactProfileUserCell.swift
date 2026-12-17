//
//  ContactProfileUserCell.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossClientDB
import UIKit
import SnapKit
import SDWebImage
import MossKit
import MossNostrKit

class ContactProfileUserCell: BaseTableViewCell {

    var avatarClickBlock: ((UIImage) -> Void)?

    @objc private func avatarButtonAction() {
        avatarClickBlock?(avatarImageView.image ?? .defaultAvatar)
    }

    var cellType: ContactProfileCellType? = .user

    // MARK: UI
    override func setupSubviews() {
        contentView.backgroundColor = .bgColorContainer
        contentView.addSubview(avatarImageView)
        contentView.addSubview(avatarButton)
        contentView.addSubview(labelContent)
        labelContent.addSubview(nameLabel)
        labelContent.addSubview(subNameLabel)
        labelContent.addSubview(descLabel)
        labelContent.addSubview(genderIcon)
    }
    
    override func buildConstraints() {
        avatarImageView.snp.makeConstraints { make in
            make.height.width.equalTo(ContactProfileBaseUI.avatarWH)
            make.left.equalToSuperview().offset(ContactProfileBaseUI.contentLROffset)
            make.centerY.equalToSuperview()
        }
        avatarButton.snp.makeConstraints { make in
            make.edges.equalTo(avatarImageView)
        }
        labelContent.snp.makeConstraints { make in
            make.left.equalTo(avatarImageView.snp.right).offset(ContactProfileBaseUI.leftContentPaddingR)
            make.right.equalToSuperview().inset(ContactProfileBaseUI.contentLROffset)
            make.centerY.equalToSuperview()
        }
        nameLabel.snp.makeConstraints { make in
            make.left.top.equalToSuperview()
            make.right.lessThanOrEqualToSuperview().inset(ContactProfileBaseUI.genderWH)
            make.bottom.equalTo(subNameLabel.snp.top)
        }
        subNameLabel.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(nameLabel.snp.bottom)
            make.bottom.equalTo(descLabel.snp.top)
        }
        descLabel.snp.makeConstraints { make in
            make.left.right.bottom.equalToSuperview()
        }
        genderIcon.snp.makeConstraints { make in
            make.width.height.equalTo(ContactProfileBaseUI.genderWH)
            make.left.equalTo(nameLabel.snp.right)
            make.top.equalTo(nameLabel)
        }
    }
    
    lazy var avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.layer.cornerRadius = 8.0
        imageView.layer.masksToBounds = true
        return imageView
    }()
    lazy var avatarButton: CustomButton = {
        let button = CustomButton()
        button.backgroundColor = .clear
        button.addTarget(self, action: #selector(avatarButtonAction), for: .touchUpInside)
        return button
    }()
    lazy var labelContent: UIView = {
        return UIView()
    }()
    lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleExtraLarge)
        label.textColor = .textColorSecondary
        return label
    }()
    lazy var subNameLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textColor = .textColorPrimary
        return label
    }()
    lazy var descLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textColor = .textColorPrimary
        return label
    }()
    lazy var genderIcon: UIImageView = {
        return UIImageView()
    }()
}

extension ContactProfileUserCell: ContactProfileCellProtocol {

    func updateUI(with userEntity: UserMetadataEntity) {
        avatarImageView.sd_setImage(with: userEntity.pictureURL, placeholderImage: .defaultAvatar)
        if let alias = userEntity.alias, alias.count > 0 {
            nameLabel.text = alias
            if let displayName = userEntity.displayName {
                subNameLabel.text = "user_name_title".localized + ": " + displayName
            } else if let name = userEntity.name {
                subNameLabel.text = "user_name_title".localized + ": " + name
            } else {
                let pubkeyName = NostrUtils.shortenPubkey(userEntity.pubkey)
                subNameLabel.text = "user_name_title".localized + ": " + pubkeyName
            }
        } else {
            nameLabel.text = userEntity.aliasUserName
            subNameLabel.text = nil
        }
        nameLabel.sizeToFit()
        if let location = userEntity.location, location.count > 0 {
            descLabel.text = "region_title".localized + ": " + location
        } else {
            descLabel.text = nil
        }
        descLabel.sizeToFit()
        if let gender = userEntity.gender, gender != .none {
            genderIcon.image = gender == .male ? .contactGenderMale : .contactGenderFemale
            genderIcon.snp.updateConstraints { make in
                make.width.height.equalTo(ContactProfileBaseUI.genderWH)
            }
        } else {
            genderIcon.image = nil
            genderIcon.snp.updateConstraints { make in
                make.width.height.equalTo(0)
            }
        }
    }
}
