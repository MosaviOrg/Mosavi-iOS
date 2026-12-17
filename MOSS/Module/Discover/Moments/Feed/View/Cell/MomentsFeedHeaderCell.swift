//
//  MomentsFeedHeaderCell.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossClientDB
import MossKit
import SnapKit
import SDWebImage

class MomentsFeedHeaderCell: MomentsFeedBaseCell {

    static var height: CGFloat {
        return imageHeight + avatarBottomHeight + imageBottomOffset
    }
    static let avatarTopOffset: CGFloat = 200.0
    static let avatarTopHeight = 40.0
    static let avatarBottomHeight = 26.0
    static var avatarSize: CGFloat {
        return avatarTopHeight + avatarBottomHeight
    }
    static var imageHeight: CGFloat {
        return SAFE_AREA_INSETS.top + NAVI_BAR_HEIGHT + avatarTopOffset + avatarTopHeight
    }
    static let imageBottomOffset: CGFloat = 30.0

    static func dismissAlpha(offset: CGFloat) -> CGFloat {
        let percent = (offset - offsetTopY) / (offsetMiddleY - offsetTopY)
        return max(0.0, min(1.0, 1.0 - percent))
    }
    static func showAlpha(offset: CGFloat) -> CGFloat {
        let percent = (offset - offsetMiddleY) / (offsetBottomY - offsetMiddleY)
        return max(0.0, min(1.0, percent))
    }
    static var offsetTopY: CGFloat {
        return avatarTopOffset
    }
    static var offsetMiddleY: CGFloat {
        return offsetTopY + avatarTopHeight
    }
    static var offsetBottomY: CGFloat {
        return offsetTopY + avatarSize
    }

    var pubkey: String? {
        didSet {
            updateUI()
        }
    }

    private func updateUI() {
        guard let pubkey else { return }

        let privacyEntity = MomentsPrivacyOpr.shared.findPrivacy(pubkey: pubkey)
        backImageView.sd_setImage(with: privacyEntity?.backgroundURL, placeholderImage: .momentsDefaultBack)

        let userMetadata = UserMetadataOpr.shared.find(pubkey: pubkey)
        avatarView.avatarURL = userMetadata?.pictureURL
        nameLabel.text = userMetadata?.aliasUserName
    }

    @objc func onAvatarTapped() {
        guard let pubkey else { return }
        ContactServiceInstance()?.pushContactProfile(with: pubkey)
    }

    // MARK: - Life Cycle

    private let bottomLayerHeight: CGFloat = 70.0
    override func layoutSubviews() {
        super.layoutSubviews()
        let layerY = Self.imageHeight - bottomLayerHeight
        bottomLayer.frame = CGRect(x: 0, y: layerY, width: backImageView.width, height: bottomLayerHeight)
    }

    override func setupSubviews() {
        contentView.addSubview(backImageView)
        contentView.addSubview(avatarView)
        contentView.addSubview(nameLabel)
        backImageView.layer.addSublayer(bottomLayer)
    }

    override func buildConstraints() {
        backImageView.snp.makeConstraints { make in
            make.left.top.right.equalToSuperview()
            make.height.equalTo(Self.imageHeight)
        }
        avatarView.snp.makeConstraints { make in
            make.width.height.equalTo(Self.avatarSize)
            make.bottom.equalToSuperview().inset(Self.imageBottomOffset)
            make.right.equalToSuperview().inset(10.0)
        }
        nameLabel.snp.makeConstraints { make in
            make.left.greaterThanOrEqualToSuperview().offset(48.0)
            make.right.equalTo(avatarView.snp.left).offset(-10.0)
            make.bottom.equalTo(backImageView).offset(-10)
        }
    }

    lazy var backImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .momentsDefaultBack
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        let tap = UITapGestureRecognizer.gestureRecognizer { [weak self] _ in
            guard let self else { return }
            delegate?.handleActions(.headerPicture, from: self)
        }
        imageView.addGestureRecognizer(tap)
        imageView.isUserInteractionEnabled = true
        return imageView
    }()

    lazy var bottomLayer: CAGradientLayer = {
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor.clear.cgColor,
            UIColor.black.withAlphaComponent(0.6).cgColor
        ]
        gradientLayer.locations = [0.0, 1.0]
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0.0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1.0)
        return gradientLayer
    }()

    lazy var avatarView: AvatarView = {
        let avatar = AvatarView()
        avatar.layer.cornerRadius = 6.0
        let tap = UITapGestureRecognizer(target: self, action: #selector(onAvatarTapped))
        avatar.addGestureRecognizer(tap)
        return avatar
    }()

    lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .white100
        label.textAlignment = .right
        label.numberOfLines = 1
        label.lineBreakMode = .byTruncatingTail
        let tap = UITapGestureRecognizer(target: self, action: #selector(onAvatarTapped))
        label.addGestureRecognizer(tap)
        label.isUserInteractionEnabled = true
        return label
    }()
}
