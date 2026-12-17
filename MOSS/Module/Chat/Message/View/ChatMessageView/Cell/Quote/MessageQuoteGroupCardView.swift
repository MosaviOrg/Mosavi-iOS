//
//  MessageQuoteGroupCardView.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit
import SDWebImage

class MessageQuoteGroupCardView: BaseView, MessageQuoteViewProtocol {
    var quoteModel: MessageModel? {
        didSet {
            updateUI()
        }
    }

    private func updateUI() {
        if let groupCardModel = quoteModel as? MessageGroupCardModel {
            groupAvatarView.sd_setImage(with: groupCardModel.groupAvatarURL, placeholderImage: .defaultGroupAvatar)
            cardLabel.text = groupCardModel.cellQuoteText
            return
        }
        if let channelCardModel = quoteModel as? MessageChannelCardModel {
            groupAvatarView.sd_setImage(with: channelCardModel.channelAvatarURL, placeholderImage: .defaultChannelAvatar)
            cardLabel.text = channelCardModel.cellQuoteText
        }
    }

    // MARK: UI

    override func setupSubviews() {
        addSubview(cardLabel)
        addSubview(groupAvatarView)
    }

    override func buildConstraints() {
        groupAvatarView.snp.makeConstraints { make in
            make.width.height.equalTo(MessageCellBaseUI.Quote.imageWH)
            make.right.centerY.equalToSuperview()
        }
        cardLabel.snp.makeConstraints { make in
            make.left.equalToSuperview()
            make.top.equalTo(groupAvatarView)
            make.right.equalTo(groupAvatarView.snp.left).offset(-4)
        }
    }

    lazy var cardLabel: UILabel = {
        let label = UILabel()
        label.font = CHAT_QUOTE_TEXT_FONT
        label.textColor = .textColorPrimary
        label.numberOfLines = 2
        label.textAlignment = .left
        return label
    }()

    lazy var groupAvatarView: UIImageView = {
        let imageView = UIImageView()
        imageView.layer.cornerRadius = 4.0
        imageView.layer.masksToBounds = true
        imageView.backgroundColor = .bgColorContainer
        return imageView
    }()
}
