//
//  MomentsContentVideoView.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossClientDB
import SDWebImage
import MossKit
import SnapKit

class MomentsContentVideoView: BaseView, MomentsPostContentViewProtocol {
    private(set) var videoInfo: MomentsPostMediaItem.VideoInfo?
    private var layout: MomentsPostVideoLayoutModel?

    func updateUI(with postModel: MomentsPostModel) {
        self.layout = postModel.contentModel.layout.videoLayout
        let videoInfo = postModel.contentModel.mediaList.first {
            switch $0 {
            case .video:
                return true
            default:
                return false
            }
        }
        if let videoInfo, case let .video(info) = videoInfo {
            updateCoverImage(info)
            updateDuration(info.duration)
            self.videoInfo = info
        }
    }

    private func updateCoverImage(_ videoInfo: MomentsPostMediaItem.VideoInfo) {
        if let previewCoverURL = videoInfo.previewCoverURL {
            coverImageView.sd_setImage(with: previewCoverURL)
            coverImageView.isHidden = false
        } else {
            // fetch cover image
            coverImageView.isHidden = true
            VideoTool.fetchVideoCover(
                localPathURL: videoInfo.localPathURL,
                videoURL: videoInfo.videoPlayURL
            ) { [weak self] coverImage in
                DispatchQueue.asyncMain { [weak self] in
                    guard let self else { return }
                    coverImageView.image = coverImage
                    coverImageView.isHidden = false
                }
            }
        }
    }

    private func updateDuration(_ duration: Int?) {
        guard let duration, duration > 0 else {
            durationLabel.isHidden = true
            return
        }
        let _duration = TimeInterval(duration)

        let time = TimeInterval(ceil(_duration / 1000.0))
        let text = time.formattedDurationString
        durationLabel.text = text
        durationLabel.isHidden = true
    }

    override func updateConstraints() {
        super.updateConstraints()
        guard let layout else { return }
        coverBackView.snp.updateConstraints { make in
            make.width.equalTo(layout.videoWidth)
        }
    }

    // MARK: - Subviews

    override func setupSubviews() {
        super.setupSubviews()
        addSubview(coverBackView)
        coverBackView.addSubview(coverImageView)
        coverBackView.addSubview(playIcon)
        coverBackView.addSubview(durationLabel)
    }

    override func buildConstraints() {
        super.buildConstraints()
        coverBackView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview()
            make.left.equalToSuperview()
            make.width.equalTo(0)
        }
        coverImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        playIcon.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.equalTo(24.0)
        }
        durationLabel.snp.makeConstraints { make in
            make.right.equalToSuperview().inset(4)
            make.bottom.equalToSuperview().inset(4)
        }
    }

    lazy var coverBackView: UIView = {
        let view = UIView()
        view.backgroundColor = .gray4
        view.layer.masksToBounds = true
        let tap = UITapGestureRecognizer(target: self, action: #selector(presentVideoPreview))
        view.addGestureRecognizer(tap)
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
