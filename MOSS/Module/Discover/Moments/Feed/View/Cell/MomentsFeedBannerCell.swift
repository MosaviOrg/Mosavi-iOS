//
//  MomentsFeedBannerCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class MomentsFeedBannerCell: MomentsFeedBaseCell {
    static var cellHeight: CGFloat {
        return 36
    }

    func updateUI(data: MomentsSubscriber.InteractionData?) {
        if let data {
            let userModel = momentsService?.userManager?.userModel(for: data.lastActionPubkey)
            avatarImageView.sd_setImage(with: userModel?.avatarURL, placeholderImage: .defaultAvatar)
            var countString = String(data.count)
            if data.count > 999 {
                countString = "999+"
            }
            titleLabel.text = String(format: "moments_feed_post_new_messages_banner_ios".localized, countString)
        }
    }

    @objc private func tapped() {
        delegate?.handleActions(.clickBanner, from: self)
    }

    override func setupSubviews() {
        super.setupSubviews()
        containerView.addSubview(avatarImageView)
        containerView.addSubview(titleLabel)
        contentView.addSubview(containerView)
    }

    override func buildConstraints() {
        super.buildConstraints()
        containerView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview()
            make.width.equalTo(160)
            make.centerX.equalToSuperview()
        }
        avatarImageView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(4)
            make.centerY.equalToSuperview()
            make.size.equalTo(28)
        }
        titleLabel.snp.makeConstraints { make in
            make.left.equalTo(avatarImageView.snp.right)
            make.centerY.equalToSuperview()
            make.right.equalToSuperview()
        }
    }

    lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .gray8
        view.layer.cornerRadius = 4

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapped))
        view.addGestureRecognizer(tapGesture)
        view.isUserInteractionEnabled = true

        return view
    }()

    lazy var avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.image = .defaultAvatar
        imageView.layer.cornerRadius = 2
        imageView.clipsToBounds = true

        return imageView
    }()

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleSmall)
        label.textColor = .textColorSecondary.darkModeVariant
        label.textAlignment = .center
        return label
    }()
}
