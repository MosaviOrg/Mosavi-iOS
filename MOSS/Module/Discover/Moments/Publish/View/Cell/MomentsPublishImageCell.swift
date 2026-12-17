//
//  MomentsPublishImageCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit
import HXPhotoPicker
import SDWebImage

class MomentsPublishImageCell: BaseCollectionViewCell {

    var imageAsset: AssetURLResult? {
        didSet {
            updateUI()
        }
    }

    func updateUI() {
        guard let imageAsset else {
            imageView.image = nil
            return
        }
        let path = imageAsset.url
        // Local image exists, load directly
        // Image memory optimize
        let thumbnailSize = CGSize(width: 320, height: 320)
        let context: [SDWebImageContextOption: Any] = [.imageThumbnailPixelSize: thumbnailSize]
        imageView.sd_setImage(with: path, placeholderImage: nil, context: context)
    }

    override func setupSubviews() {
        contentView.addSubview(imageView)
    }

    override func buildConstraints() {
        imageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.layer.masksToBounds = true
        return imageView
    }()
}
