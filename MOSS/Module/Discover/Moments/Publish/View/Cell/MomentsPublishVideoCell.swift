//
//  MomentsPublishVideoCell.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossKit
import SnapKit
import HXPhotoPicker
import AVFoundation
import SDWebImage

class MomentsPublishVideoCell: BaseCollectionViewCell {

    static let minWH: CGFloat = 150.0
    static let maxWH: CGFloat = 210.0

    static func calculateCellSize(videoSize: CGSize) -> CGSize {
        let scale = videoSize.width / videoSize.height
        if scale > 1.0 {
            // Landscape video
            let height = minWH
            let width = maxWH
            return CGSize(width: width, height: height)
        } else {
            let width = minWH
            let height = maxWH
            return CGSize(width: width, height: height)
        }
    }

    var videoAsset: AssetURLResult? {
        didSet {
            updateUI()
        }
    }

    var videoSize: CGSize? {
        didSet {
            guard let videoSize else { return }
            let size = MomentsPublishVideoCell.calculateCellSize(videoSize: videoSize)
            coverBackView.snp.remakeConstraints { make in
                make.left.centerY.equalToSuperview()
                make.size.equalTo(size)
            }
        }
    }

    func updateUI() {
        guard let videoAsset else {
            coverImageView.image = nil
            return
        }
        let url = videoAsset.url
        if VideoTool.videoCoverCacheExists(localPathURL: url, videoURL: nil) {
            let coverCachePathURL = VideoTool.videoCoverCachePathURL(localPathURL: url, videoURL: nil)
            coverImageView.sd_setImage(with: coverCachePathURL)
        } else {
            VideoTool.fetchVideoCover(localPathURL: url, videoURL: nil) { [weak self] image in
                guard let image else { return }
                DispatchQueue.main.async {
                    self?.coverImageView.image = image
                }
            }
        }
    }

    override func setupSubviews() {
        contentView.backgroundColor = .clear
        contentView.addSubview(coverBackView)
        coverBackView.addSubview(coverImageView)
        coverBackView.addSubview(playIcon)
    }

    override func buildConstraints() {
        coverBackView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        coverImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        playIcon.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.equalTo(24.0)
        }
    }

    lazy var coverBackView: UIView = {
        let view = UIView()
        view.backgroundColor = .gray4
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
}
