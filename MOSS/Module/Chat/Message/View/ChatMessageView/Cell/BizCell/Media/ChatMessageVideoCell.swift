//
//  ChatMessageVideoCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit
import SDWebImage

class ChatMessageVideoCell: ChatMessageBaseCell {

    var videoModel: MessageVideoModel? {
        return cellModel as? MessageVideoModel
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        videoModel?.videoDelegate = nil
    }

    override func updateUI() {
        super.updateUI()
        guard let videoModel else {
            return
        }
        videoModel.videoDelegate = self
        updateVideoContent(with: videoModel)
        durationLabel.text = videoModel.videoDurationText
    }

    // MARK: Cover Loading

    func updateVideoContent(with videoModel: MessageVideoModel) {
        if loadCachedCover(with: videoModel) {
            return
        }
        loadRemoteOrGeneratedCover(with: videoModel)
    }

    func loadCachedCover(with videoModel: MessageVideoModel) -> Bool {
        guard videoModel.videoCoverCacheExists,
              let videoCoverCachePathURL = videoModel.videoCoverCachePathURL else {
            return false
        }
        // On a cache hit, both regular and encrypted videos show the local cover file directly.
        coverImageView.sd_setImage(with: videoCoverCachePathURL)
        coverImageView.isHidden = false
        return true
    }

    func loadRemoteOrGeneratedCover(with videoModel: MessageVideoModel) {
        if let coverURL = videoModel.coverDisplayURL {
            coverImageView.sd_setImage(with: coverURL)
            coverImageView.isHidden = false
        } else {
            videoModel.fetchVideoThumbnail()
            coverImageView.isHidden = true
        }
    }

    // MARK: UI
    override func setupSubviews() {
        super.setupSubviews()
        containerView.addSubview(coverBackView)
        coverBackView.addSubview(coverImageView)
        coverBackView.addSubview(playIcon)
        coverBackView.addSubview(durationLabel)
    }

    override func buildConstraints() {
        super.buildConstraints()
        coverBackView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        coverImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        playIcon.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.equalTo(MessageCellBaseUI.Media.playIconWH)
        }
        durationLabel.snp.makeConstraints { make in
            make.right.equalToSuperview().inset(4)
            make.bottom.equalToSuperview().inset(4)
        }
    }

    lazy var coverBackView: UIView = {
        let view = UIView()
        view.backgroundColor = .gray4
        view.layer.cornerRadius = 4.0
        view.layer.masksToBounds = true
        return view
    }()

    lazy var coverImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        return imageView
    }()

    lazy var playIcon: UIImageView = {
        return UIImageView(image: .videoPlay24)
    }()

    lazy var durationLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyExtraSmall)
        label.textColor = .white100

        label.layer.shadowColor = UIColor.black.withAlphaComponent(0.5).cgColor
        label.layer.shadowOffset = CGSize(width: 0, height: 0)
        label.layer.shadowOpacity = 1
        label.layer.shadowRadius = 6
        return label
    }()
}

extension ChatMessageVideoCell: MessageVideoModelDelegate {
    func getVideoCoverCompletion(model: MessageVideoModel) {
        guard cellModel?.messageID == model.messageID else {
            return
        }
        updateUI()
    }
}
