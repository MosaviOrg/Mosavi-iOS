//
//  ChatMediaListCell.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossKit
import SDWebImage
import SnapKit
import UIKit

final class ChatMediaListCell: BaseCollectionViewCell {
    private var representedMessageID: String?

    override func prepareForReuse() {
        super.prepareForReuse()
        representedMessageID = nil
        imageView.sd_cancelCurrentImageLoad()
        imageView.image = nil
        playImageView.isHidden = true
        durationLabel.isHidden = true
        durationLabel.text = nil
    }

    override func setupSubviews() {
        contentView.addSubview(imageView)
        contentView.addSubview(playImageView)
        contentView.addSubview(durationLabel)
    }

    override func buildConstraints() {
        imageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        playImageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.equalTo(24.0)
        }
        durationLabel.snp.makeConstraints { make in
            make.right.bottom.equalToSuperview().inset(4.0)
        }
    }

    func update(model: MessageModel) {
        representedMessageID = model.messageID
        imageView.sd_cancelCurrentImageLoad()
        imageView.image = nil

        if let imageModel = model as? MessageImageModel {
            playImageView.isHidden = true
            durationLabel.isHidden = true
            loadImage(model: imageModel)
        } else if let videoModel = model as? MessageVideoModel {
            playImageView.isHidden = false
            durationLabel.isHidden = false
            durationLabel.text = videoModel.videoDurationText
            loadVideoCover(model: videoModel)
        }
    }

    func transitionView(messageID: String) -> UIView? {
        guard representedMessageID == messageID else { return nil }
        return imageView
    }

    private func loadImage(model: MessageImageModel) {
        if let encryptedModel = model as? EncryptedImageMessageModel {
            loadEncryptedImage(model: encryptedModel)
        } else if model.localFileExists, let localPathURL = model.localPathURL {
            imageView.sd_setImage(with: localPathURL)
        } else if model.imageCacheExists, let imageCachePath = model.imageCachePath {
            imageView.image = UIImage(contentsOfFile: imageCachePath)
        } else if model.thumbCacheExists, let thumbCachePath = model.thumbCachePath {
            imageView.image = UIImage(contentsOfFile: thumbCachePath)
        } else {
            imageView.sd_setImage(with: model.thumbImageURL)
        }
    }

    private func loadEncryptedImage(model: EncryptedImageMessageModel) {
        if model.localFileExists, let localPathURL = model.localPathURL {
            imageView.sd_setImage(with: localPathURL)
        } else if model.thumbCacheExists, let thumbCachePath = model.thumbCachePath {
            imageView.image = UIImage(contentsOfFile: thumbCachePath)
        } else if let url = model.encryptedThumbImageURL,
                  let context = model.encryptedThumbImageContext {
            imageView.sd_setImage(with: url, placeholderImage: nil, context: context)
        }
    }

    private func loadVideoCover(model: MessageVideoModel) {
        if let encryptedModel = model as? EncryptedVideoMessageModel {
            if encryptedModel.videoCoverCacheExists,
               let cacheURL = encryptedModel.videoCoverCachePathURL {
                imageView.sd_setImage(with: cacheURL)
            } else if let url = encryptedModel.encryptedCoverImageURL,
                      let context = encryptedModel.encryptedCoverImageContext {
                imageView.sd_setImage(with: url, placeholderImage: nil, context: context)
            }
        } else if model.videoCoverCacheExists,
                  let cacheURL = model.videoCoverCachePathURL {
            imageView.sd_setImage(with: cacheURL)
        } else if let coverURL = model.coverDisplayURL {
            imageView.sd_setImage(with: coverURL)
        } else {
            let messageID = model.messageID
            VideoTool.fetchVideoCover(
                localPathURL: model.localPathURL,
                videoURL: model.remoteVideoURL
            ) { [weak self] image in
                guard let self, representedMessageID == messageID else { return }
                imageView.image = image
            }
        }
    }

    private lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.backgroundColor = .black50
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        return imageView
    }()

    private lazy var playImageView: UIImageView = {
        let imageView = UIImageView(image: .videoPlay24)
        imageView.isHidden = true
        return imageView
    }()

    private lazy var durationLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyExtraSmall)
        label.textColor = .white100
        label.layer.shadowColor = UIColor.black.cgColor
        label.layer.shadowOpacity = 0.8
        label.layer.shadowRadius = 1.0
        label.layer.shadowOffset = .zero
        label.isHidden = true
        return label
    }()
}

final class ChatMediaListHeaderView: UICollectionReusableView {
    static let reuseIdentifier = String(describing: ChatMediaListHeaderView.self)

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .gray14
        addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(16.0)
            make.centerY.equalToSuperview()
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func update(title: String) {
        titleLabel.text = title
    }

    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = UIColor.white100.withAlphaComponent(0.9)
        return label
    }()
}
