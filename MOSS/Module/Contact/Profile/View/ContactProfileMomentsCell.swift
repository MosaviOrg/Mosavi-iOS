//
//  ContactProfileMomentsCell.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit
import SnapKit
import SDWebImage

extension ContactProfileMomentsCell {
    class ImageCell: BaseCollectionViewCell {
        private let imageView = UIImageView()

        override init(frame: CGRect) {
            super.init(frame: frame)
            imageView.backgroundColor = .gray4
            imageView.contentMode = .scaleAspectFill
            imageView.clipsToBounds = true
            contentView.addSubview(imageView)
            imageView.snp.makeConstraints { $0.edges.equalToSuperview() }
        }

        func configure(with url: URL?) {
            imageView.sd_setImage(with: url)
        }

        required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    }
}

extension ContactProfileMomentsCell: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return min(mediaItemList.count, 4)
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: ImageCell.cellIdentifier, for: indexPath)
        let mediaItem = mediaItemList[indexPath.item]
        if let imageCell = cell as? ImageCell {
            switch mediaItem {
            case .image(let item):
                imageCell.configure(with: item.profilePreviewURL)
            case .video(let item):
                imageCell.configure(with: item.profilePreviewURL)
            case .unknown:
                break
            }
        }
        return cell
    }
}

private extension MomentsPostMediaItem.ImageInfo {
    var profilePreviewURL: URL? {
        return MomentsMediaURLBuilder.thumbnailURL(thumbnail: thumbnail, original: url)
    }
}

private extension MomentsPostMediaItem.VideoInfo {
    var profilePreviewURL: URL? {
        return MomentsMediaURLBuilder.videoCoverURL(thumbnail: thumbnail, cover: cover)
    }
}

class ContactProfileMomentsCell: BaseTableViewCell, ContactProfileCellProtocol {

    var cellType: ContactProfileCellType? = .moments

    var mediaItemList: [MomentsPostMediaItem] = [] {
        didSet {
            previewCollectionView.reloadData()
        }
    }

    override func setupSubviews() {
        contentView.backgroundColor = .bgColorContainer
        contentView.addSubview(titleLabel)
        contentView.addSubview(arrowIcon)
        contentView.addSubview(previewCollectionView)
    }

    override func buildConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(ContactProfileBaseUI.contentLROffset)
            make.centerY.equalToSuperview()
            make.width.equalTo(ContactProfileBaseUI.leftContentWidth)
        }
        arrowIcon.snp.makeConstraints { make in
            make.right.equalToSuperview().inset(ContactProfileBaseUI.contentLROffset)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(ContactProfileBaseUI.arrowIconWH)
        }
        previewCollectionView.snp.makeConstraints { make in
            make.left.equalTo(titleLabel.snp.right).offset(ContactProfileBaseUI.leftContentPaddingR)
            make.right.equalTo(arrowIcon.snp.left).offset(-ContactProfileBaseUI.arrowPaddingL)
            make.height.equalTo(ContactProfileBaseUI.Moments.previewWH)
            make.centerY.equalToSuperview()
        }
    }

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorSecondary
        label.text = "moments_title_generic".localized
        label.textAlignment = .left
        label.adjustsFontSizeToFitWidth = true
        return label
    }()

    lazy var previewCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 4
        layout.itemSize = CGSize(width: ContactProfileBaseUI.Moments.previewWH,
                                 height: ContactProfileBaseUI.Moments.previewWH)

        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.backgroundColor = .clear
        collectionView.isScrollEnabled = false
        collectionView.dataSource = self
        collectionView.register(ImageCell.self, forCellWithReuseIdentifier: ImageCell.cellIdentifier)
        collectionView.isUserInteractionEnabled = false
        return collectionView
    }()

    lazy var arrowIcon: UIImageView = {
        return UIImageView(image: .rightArrow24)
    }()
}
