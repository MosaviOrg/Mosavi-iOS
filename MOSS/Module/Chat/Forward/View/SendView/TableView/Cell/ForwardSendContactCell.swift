//
//  ForwardSendContactCell.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossClientDB
import MossKit
import SnapKit

class ForwardSendContactCell: BaseTableViewCell, ChatForwardSendCellProtocol {
    static let cardHeight: CGFloat = 68.0
    static let cardWidth: CGFloat = 172.0
    static let bottomPadding: CGFloat = 4
    static var cellHeight: CGFloat {
        return cardHeight + bottomPadding
    }

    func bind(sharedData: ForwardSharedData?) {
        guard let firstItem = sharedData?.firstItem else {
            return
        }
        switch firstItem {
        case .contact(let pubkey):
            let userMetadata = UserMetadataOpr.shared.find(pubkey: pubkey)
            contactAvatarView.avatarURL = userMetadata?.pictureURL
            nameLabel.text = userMetadata?.userName
            cardLabel.text = "message_tag_contact".localized
        case .channelShare(let channelCard):
            contactAvatarView.channelAvatarURL = channelCard.pictureURL
            nameLabel.text = channelCard.name
            cardLabel.text = "message_tag_channel_card".localized
        default:
            break
        }
    }

    override func setupSubviews() {
        contentView.addSubview(cardBackView)
        cardBackView.addSubview(contactAvatarView)
        cardBackView.addSubview(nameLabel)
        cardBackView.addSubview(separatorLine)
        cardBackView.addSubview(cardLabel)
    }

    override func buildConstraints() {
        cardBackView.snp.makeConstraints { make in
            make.width.equalTo(Self.cardWidth)
            make.height.equalTo(Self.cardHeight)
            make.centerX.equalToSuperview()
            make.top.equalToSuperview()
        }
        contactAvatarView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(8)
            make.top.equalToSuperview().offset(8)
            make.width.height.equalTo(34)
        }
        nameLabel.snp.makeConstraints { make in
            make.left.equalTo(contactAvatarView.snp.right).offset(6)
            make.right.equalToSuperview().inset(8)
            make.centerY.equalTo(contactAvatarView)
        }
        separatorLine.snp.makeConstraints { make in
            make.top.equalTo(contactAvatarView.snp.bottom).offset(4)
            make.left.equalToSuperview().offset(8)
            make.right.equalToSuperview().inset(8)
            make.height.equalTo(UIDevice.onePixel)
        }
        cardLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(8)
            make.right.equalToSuperview().inset(8)
            make.top.equalTo(separatorLine.snp.bottom).offset(4)
        }
    }

    lazy var cardBackView: UIView = {
        let view = UIView()
        view.backgroundColor = .bgColorContainer
        view.layer.cornerRadius = 4.0
        view.layer.masksToBounds = true
        return view
    }()

    lazy var contactAvatarView: AvatarView = {
        return AvatarView()
    }()

    lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyExtraSmall)
        label.textColor = .textColorPrimary
        label.textAlignment = .left
        label.numberOfLines = 1
        return label
    }()

    lazy var cardLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .bodyExtraSmall)
        label.textColor = .textColorDisabled
        label.text = "message_tag_contact".localized
        label.textAlignment = .left
        return label
    }()
}
