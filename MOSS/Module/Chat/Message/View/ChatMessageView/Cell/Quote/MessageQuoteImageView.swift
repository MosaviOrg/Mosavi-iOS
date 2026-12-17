//
//  MessageQuoteImageView.swift
//  MOSS
//

import MossClientUI
import MossClientCore
import Foundation
import MossKit
import SnapKit
import SDWebImage

class MessageQuoteImageView: BaseView, MessageQuoteViewProtocol {

    var quoteModel: MessageModel? {
        didSet {
            updateUI()
        }
    }

    private func updateUI() {
        guard let imageModel = quoteModel as? MessageImageModel else {
            imageView.image = nil
            userNameLabel.text = nil
            return
        }
        userNameLabel.text = imageModel.userModel.userName + ": "
        if imageModel.localFileExists {
            // Image memory optimize
            let thumbnailSize = CGSize(width: 80, height: 80)
            let context: [SDWebImageContextOption: Any] = [.imageThumbnailPixelSize: thumbnailSize]
            imageView.sd_setImage(with: imageModel.localPathURL, placeholderImage: nil, context: context)
        } else if let encryptedModel = imageModel as? EncryptedImageMessageModel {
            if encryptedModel.thumbCacheExists {
                imageView.sd_setImage(with: encryptedModel.thumbImageURL)
            } else if let thumbURL = encryptedModel.encryptedThumbImageURL,
                      let context = encryptedModel.encryptedThumbImageContext {
                imageView.image = nil
                let messageID = encryptedModel.messageID
                imageView.sd_setImage(with: thumbURL, placeholderImage: nil, context: context, progress: nil, completed: { [weak self] image, error, _, url in
                    guard let self, self.quoteModel?.messageID == messageID, url == thumbURL else {
                        return
                    }
                    if image == nil || error != nil {
                        MSLogger.error("Encrypted quote image thumbnail download failed: \(String(describing: error))", category: .network)
                    }
                })
            } else {
                imageView.image = nil
            }
        } else {
            imageView.sd_setImage(with: imageModel.thumbImageURL)
        }
        userNameLabel.snp.remakeConstraints { make in
            let height = imageModel.layoutModel.quoteTextLine * Int(MessageCellBaseUI.Quote.textMinHeight)
            make.height.equalTo(height)
            make.top.equalTo(imageView)
            make.left.equalToSuperview()
            make.right.equalTo(imageView.snp.left).offset(-4)
        }
    }

    // MARK: UI
    override func setupSubviews() {
        addSubview(userNameLabel)
        addSubview(imageView)
    }

    override func buildConstraints() {
        imageView.snp.makeConstraints { make in
            make.width.height.equalTo(MessageCellBaseUI.Quote.imageWH)
            make.right.centerY.equalToSuperview()
        }
        userNameLabel.snp.makeConstraints { make in
            make.left.height.centerY.equalToSuperview()
            make.right.equalTo(imageView.snp.left).offset(-4)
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

    lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.layer.cornerRadius = 4.0
        imageView.layer.masksToBounds = true
        imageView.contentMode = .scaleAspectFill
        imageView.backgroundColor = .bgColorContainer
        return imageView
    }()
}
