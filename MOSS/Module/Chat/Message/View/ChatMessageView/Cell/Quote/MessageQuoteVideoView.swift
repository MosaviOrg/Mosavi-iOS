//
//  MessageQuoteVideoView.swift
//  MOSS
//

import MossClientUI
import MossClientCore
import Foundation
import MossKit
import SnapKit
import SDWebImage

class MessageQuoteVideoView: BaseView, MessageQuoteViewProtocol {
    var quoteModel: MessageModel? {
        didSet {
            updateUI()
        }
    }

    private func updateUI() {
        guard let videoModel = quoteModel as? MessageVideoModel else {
            imageView.image = nil
            userNameLabel.text = nil
            return
        }
        userNameLabel.text = videoModel.userModel.userName + ": "
        if videoModel.videoCoverCacheExists {
            imageView.sd_setImage(with: videoModel.videoCoverCachePathURL)
        } else if let encryptedModel = videoModel as? EncryptedVideoMessageModel {
            imageView.image = nil
            let messageID = encryptedModel.messageID
            guard let coverURL = encryptedModel.encryptedCoverImageURL,
                  let context = encryptedModel.encryptedCoverImageContext else {
                return
            }
            imageView.sd_setImage(with: coverURL, placeholderImage: nil, context: context, progress: nil, completed: { [weak self] image, error, _, url in
                guard let self, self.quoteModel?.messageID == messageID, url == coverURL else {
                    return
                }
                if image == nil || error != nil {
                    MSLogger.error("Encrypted quote video cover download failed: \(String(describing: error))", category: .network)
                }
            })
        } else if let coverURL = videoModel.coverDisplayURL {
            imageView.sd_setImage(with: coverURL)
        } else {
            videoModel.fetchVideoThumbnail()
        }
        userNameLabel.snp.remakeConstraints { make in
            let height = videoModel.layoutModel.quoteTextLine * Int(MessageCellBaseUI.Quote.textMinHeight)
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
        addSubview(playIcon)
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
        playIcon.snp.makeConstraints { make in
            make.width.height.equalTo(24.0)
            make.center.equalTo(imageView)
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
        imageView.backgroundColor = .bgColorContainer
        imageView.contentMode = .scaleAspectFill
        return imageView
    }()

    lazy var playIcon: UIImageView = {
        return UIImageView(image: .videoPlay24)
    }()
}
