//
//  MessageQuoteContactView.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit
import SDWebImage

class MessageQuoteContactView: BaseView, MessageQuoteViewProtocol {

    var quoteModel: MessageModel? {
        didSet {
            updateUI()
        }
    }

    private func updateUI() {
        guard let contactModel = quoteModel as? MessageContactModel else {
            return
        }
        userNameLabel.text = contactModel.cellQuoteText
        contactAvatarView.sd_setImage(with: contactModel.contactAvatarURL,
                                      placeholderImage: .defaultAvatar)
        userNameLabel.snp.remakeConstraints { make in
            let height = contactModel.layoutModel.quoteTextLine * Int(MessageCellBaseUI.Quote.textMinHeight)
            make.height.equalTo(height)
            make.top.equalTo(contactAvatarView)
            make.left.equalToSuperview()
            make.right.equalTo(contactAvatarView.snp.left).offset(-4)
        }
    }

    // MARK: UI
    override func setupSubviews() {
        addSubview(userNameLabel)
        addSubview(contactAvatarView)
    }

    override func buildConstraints() {
        contactAvatarView.snp.makeConstraints { make in
            make.width.height.equalTo(MessageCellBaseUI.Quote.imageWH)
            make.right.centerY.equalToSuperview()
        }
        userNameLabel.snp.makeConstraints { make in
            make.left.height.centerY.equalToSuperview()
            make.right.equalTo(contactAvatarView.snp.left).offset(-4)
        }
    }

    lazy var userNameLabel: UILabel = {
        let label = UILabel()
        label.font = CHAT_QUOTE_TEXT_FONT
        label.textColor = .textColorPrimary
        label.numberOfLines = 2
        label.textAlignment = .left
        return label
    }()

    lazy var contactAvatarView: UIImageView = {
        let imageView = UIImageView()
        imageView.layer.cornerRadius = 4.0
        imageView.layer.masksToBounds = true
        imageView.backgroundColor = .bgColorContainer
        return imageView
    }()
}
