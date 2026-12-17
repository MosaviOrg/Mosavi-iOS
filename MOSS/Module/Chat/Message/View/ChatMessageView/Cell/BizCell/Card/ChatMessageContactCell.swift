//
//  ChatMessageContactCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class ChatMessageContactCell: ChatMessageBaseCell {
    var contactModel: MessageContactModel? {
        return cellModel as? MessageContactModel
    }

    override func updateUI() {
        super.updateUI()
        guard let contactModel else {
            return
        }
        contactAvatarView.avatarURL = contactModel.contactAvatarURL
        contactNameLabel.text = contactModel.contactName
        contactAvatarView.snp.remakeConstraints { make in
            make.width.height.equalTo(MessageCellBaseUI.Contact.avatarWH)
            make.top.equalToSuperview().offset(MessageCellBaseUI.Contact.TBOffset)
            make.left.equalToSuperview().offset(MessageCellBaseUI.Contact.TBOffset)
        }
    }

    // MARK: UI
    override func setupSubviews() {
        super.setupSubviews()
        containerView.addSubview(cardBackView)
        cardBackView.addSubview(contactAvatarView)
        cardBackView.addSubview(contactNameLabel)
        cardBackView.addSubview(separatorLine)
        cardBackView.addSubview(cardLabel)
    }

    override func buildConstraints() {
        super.buildConstraints()
        cardBackView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        contactAvatarView.snp.makeConstraints { make in
            make.width.height.equalTo(0)
            make.top.equalToSuperview().offset(MessageCellBaseUI.Contact.TBOffset)
            make.left.equalToSuperview().offset(MessageCellBaseUI.Contact.TBOffset)
        }
        contactNameLabel.snp.makeConstraints { make in
            make.centerY.equalTo(contactAvatarView)
            make.left.equalTo(contactAvatarView.snp.right).offset(MessageCellBaseUI.Contact.avatarPadding)
            make.right.equalToSuperview().inset(MessageCellBaseUI.Contact.LROffset)
        }
        separatorLine.snp.makeConstraints { make in
            make.height.equalTo(UIDevice.onePixel)
            make.left.equalTo(contactAvatarView)
            make.right.equalTo(contactNameLabel)
            make.top.equalTo(contactAvatarView.snp.bottom).offset(MessageCellBaseUI.Contact.avatarPadding)
        }
        cardLabel.snp.makeConstraints { make in
            make.left.equalTo(contactAvatarView)
            make.right.equalTo(separatorLine)
            make.top.equalTo(separatorLine.snp.bottom)
            make.bottom.equalToSuperview()
        }
    }

    lazy var cardBackView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 4.0
        view.backgroundColor = .bgColorContainer
        return view
    }()

    lazy var contactAvatarView: AvatarView = {
        return AvatarView()
    }()

    lazy var contactNameLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .titleMedium)
        label.textColor = .textColorPrimary
        label.textAlignment = .left
        label.numberOfLines = 1
        return label
    }()

    lazy var cardLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .bodySmall)
        label.textColor = .textColorDisabled
        label.text = "message_tag_contact".localized
        label.textAlignment = .left
        return label
    }()
}
