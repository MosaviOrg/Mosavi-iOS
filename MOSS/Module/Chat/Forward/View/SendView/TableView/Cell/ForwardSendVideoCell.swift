//
//  ForwardSendVideoCell.swift
//  MOSS
//

import MossClientUI
import Foundation
import MossClientNet
import SnapKit
import MossKit
import AVFoundation
import SDWebImage

class ForwardSendVideoCell: BaseTableViewCell, ChatForwardSendCellProtocol {

    static let videoHeight: CGFloat = 120
    static let bottomPadding: CGFloat = 4
    static var cellHeight: CGFloat {
        return videoHeight + bottomPadding
    }
    private var encryptedVideoPlaintext: String?

    func bind(sharedData: ForwardSharedData?) {
        guard case let .video(video) = sharedData?.firstItem else {
            return
        }
        coverImageView.image = nil
        switch video {
        case .local(let url):
            encryptedVideoPlaintext = nil
            refresh(localVideo: url)
        case .remote(let url, let size, let duration, let cover):
            encryptedVideoPlaintext = nil
            refresh(remoteVideo: url, size: size, duration: duration, cover: cover)
        case .encryptedRemote(let video):
            refresh(encryptedVideo: video)
        }
    }

    func refresh(remoteVideo url: URL, size: CGSize, duration: Int, cover: URL?) {
        let durationText = TimeInterval(duration / 1000).formattedDurationString
        durationLabel.text = durationText

        let scale = size.width / size.height
        let videoWidth = Self.videoHeight * scale
        coverImageView.sd_setImage(with: cover)
        coverImageView.snp.remakeConstraints { make in
            make.top.centerX.equalToSuperview()
            make.width.equalTo(videoWidth)
            make.height.equalTo(Self.videoHeight)
        }
    }

    func refresh(localVideo url: URL) {
        let asset = AVAsset(url: url)
        let duration = asset.durationInSeconds
        let durationText = TimeInterval(duration).formattedDurationString
        durationLabel.text = durationText

        asset.generateThumbnail { [weak self] thumbnail in
            guard let self else { return }
            DispatchQueue.asyncMain { [weak self] in
                self?.refreshCoverImage(thumbnail: thumbnail)
            }
        }
    }

    func refreshCoverImage(thumbnail: UIImage?) {
        guard let thumbnail else { return }
        let scale = thumbnail.size.width / thumbnail.size.height
        let videoWidth = Self.videoHeight * scale
        coverImageView.image = thumbnail
        coverImageView.snp.remakeConstraints { make in
            make.top.centerX.equalToSuperview()
            make.width.equalTo(videoWidth)
            make.height.equalTo(Self.videoHeight)
        }
    }

    private func refresh(encryptedVideo video: ForwardSharedItem.EncryptedVideo) {
        encryptedVideoPlaintext = video.plaintext
        durationLabel.text = TimeInterval(video.duration / 1000).formattedDurationString
        guard let source = encryptedSource(
            plaintext: video.plaintext,
            thumbnail: video.thumbnail,
            fileKey: video.fileKey
        ) else {
            return
        }

        if let cachedURL = EncryptedMessageImageSDWebImage.cacheURL(source: source, thumbnail: true) {
            refreshCoverImage(thumbnail: UIImage(contentsOfFile: cachedURL.path))
            return
        }

        guard let coverURL = EncryptedMessageImageSDWebImage.remoteURL(source: source, thumbnail: true),
              let context = EncryptedMessageImageSDWebImage.context(source: source, thumbnail: true) else {
            return
        }
        coverImageView.sd_setImage(with: coverURL, placeholderImage: nil, context: context, progress: nil, completed: { [weak self] loadedImage, error, _, url in
            guard self?.encryptedVideoPlaintext == video.plaintext, url == coverURL else {
                return
            }
            if let loadedImage, error == nil {
                self?.refreshCoverImage(thumbnail: loadedImage)
            } else {
                ChatELog("ForwardSendVideoCell download encrypted cover failed: \(String(describing: error))")
            }
        })
    }

    private func encryptedSource(plaintext: String, thumbnail: String?, fileKey: String) -> EncryptedMessageSource? {
        guard let fileKeyData = Data(base64Encoded: fileKey) else {
            return nil
        }
        return EncryptedMessageSource(plaintext: plaintext, thumbPath: thumbnail, fileKey: fileKeyData, kind: .video)
    }

    // MARK: - UI

    override func setupSubviews() {
        contentView.addSubview(coverImageView)
        contentView.addSubview(playIcon)
        contentView.addSubview(durationLabel)
    }

    override func buildConstraints() {
        coverImageView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.left.equalToSuperview().offset(20)
            make.right.equalToSuperview().offset(-20)
            make.height.equalTo(Self.videoHeight)
        }
        playIcon.snp.makeConstraints { make in
            make.center.equalTo(coverImageView)
            make.width.height.equalTo(24)
        }
        durationLabel.snp.makeConstraints { make in
            make.left.equalTo(coverImageView).offset(4)
            make.bottom.equalTo(coverImageView).offset(-4)
        }
    }

    lazy var coverImageView: UIImageView = {
        let view = UIImageView()
        view.contentMode = .scaleAspectFit
        return view
    }()

    lazy var playIcon: UIImageView = {
        return .init(image: .videoPlay24)
    }()

    lazy var durationLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white100
        label.font = .pingFangRegular(ofSize: .bodyExtraSmall)
        label.layer.shadowColor = UIColor.black50.cgColor
        label.layer.shadowOffset = .zero
        label.layer.shadowRadius = 6
        label.layer.shadowOpacity = 1
        label.layer.masksToBounds = false
        return label
    }()
}
