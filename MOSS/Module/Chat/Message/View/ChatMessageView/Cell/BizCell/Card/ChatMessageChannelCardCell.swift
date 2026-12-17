//
//  ChatMessageChannelCardCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class ChatMessageChannelCardCell: ChatMessageBaseCell {
    var channelCardModel: MessageChannelCardModel? {
        return cellModel as? MessageChannelCardModel
    }

    override func updateUI() {
        super.updateUI()
        guard let channelCardModel else {
            return
        }
        channelAvatarView.channelAvatarURL = channelCardModel.channelAvatarURL
        channelNameLabel.text = channelCardModel.channelName
        channelDescLabel.text = channelCardModel.descText

        channelAvatarView.snp.remakeConstraints { make in
            make.width.height.equalTo(MessageCellBaseUI.Contact.avatarWH)
            make.top.equalToSuperview().offset(MessageCellBaseUI.Contact.TBOffset)
            make.left.equalToSuperview().offset(MessageCellBaseUI.Contact.TBOffset)
        }
    }

    // MARK: UI
    override func setupSubviews() {
        super.setupSubviews()
        containerView.addSubview(cardBackView)
        cardBackView.addSubview(channelAvatarView)
        cardBackView.addSubview(channelNameLabel)
        cardBackView.addSubview(separatorLine)
        cardBackView.addSubview(channelDescLabel)
    }

    override func buildConstraints() {
        super.buildConstraints()
        cardBackView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        channelAvatarView.snp.makeConstraints { make in
            make.width.height.equalTo(0)
            make.top.equalToSuperview().offset(MessageCellBaseUI.Contact.TBOffset)
            make.left.equalToSuperview().offset(MessageCellBaseUI.Contact.TBOffset)
        }
        channelNameLabel.snp.makeConstraints { make in
            make.centerY.equalTo(channelAvatarView)
            make.left.equalTo(channelAvatarView.snp.right).offset(MessageCellBaseUI.Contact.avatarPadding)
            make.right.equalToSuperview().inset(MessageCellBaseUI.Contact.LROffset)
        }
        separatorLine.snp.makeConstraints { make in
            make.height.equalTo(UIDevice.onePixel)
            make.left.equalTo(channelAvatarView)
            make.right.equalTo(channelNameLabel)
            make.top.equalTo(channelAvatarView.snp.bottom).offset(MessageCellBaseUI.Contact.avatarPadding)
        }
        channelDescLabel.snp.makeConstraints { make in
            make.left.equalTo(channelAvatarView)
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

    lazy var channelAvatarView: AvatarView = {
        return AvatarView()
    }()

    lazy var channelNameLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .titleMedium)
        label.textColor = .textColorPrimary
        label.textAlignment = .left
        label.numberOfLines = 1
        return label
    }()

    lazy var channelDescLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .bodySmall)
        label.textColor = .textColorDisabled
        label.textAlignment = .left
        label.numberOfLines = 1
        label.text = "message_tag_channel_card_desc".localized
        return label
    }()
}
