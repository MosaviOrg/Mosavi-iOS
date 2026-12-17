//
//  DiscoverTabMomentsCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

/// Moments post entry
class DiscoverTabMomentsCell: DiscoverTabBaseCell {
    func updateUI(post: MomentsPost?, userModel: MomentsUserModel?, interactionCount: Int?) {
        updateLocalizedText()
        if let userModel {
            avatarImageView.avatarURL = userModel.avatarURL
            avatarImageView.isHidden = false
            redCricleView.isHidden = false
        } else {
            avatarImageView.isHidden = true
            redCricleView.isHidden = true
        }

        if let interactionCount, interactionCount > 0 {
            badgeLabel.text = interactionCount > 999 ? "999+" : "\(interactionCount)"
            badgeView.isHidden = false
            badgeLabel.isHidden = false
        } else {
            badgeView.isHidden = true
            badgeLabel.isHidden = true
        }
    }

    private func updateLocalizedText() {
        titleLabel.text = "moments_title_generic".localized
    }

    override func setupSubviews() {
        super.setupSubviews()

        iconImageView.image = .discoverMomentsIcon
        updateLocalizedText()

        contentView.addSubview(avatarImageView)
        contentView.addSubview(redCricleView)
        badgeView.addSubview(badgeLabel)
        contentView.addSubview(badgeView)
        badgeView.layer.cornerRadius = 8
    }

    override func buildConstraints() {
        super.buildConstraints()

        avatarImageView.snp.makeConstraints { make in
            make.right.equalTo(rightArrowImageView.snp.left).offset(-8)
            make.centerY.equalToSuperview()
            make.size.equalTo(32)
        }
        redCricleView.snp.makeConstraints { make in
            make.top.equalTo(avatarImageView.snp.top).offset(-2)
            make.right.equalTo(avatarImageView.snp.right).offset(2)
            make.size.equalTo(6)
        }
        badgeView.snp.makeConstraints { make in
            make.left.equalTo(titleLabel.snp.right).offset(8)
            make.centerY.equalTo(titleLabel.snp.centerY)
            make.height.equalTo(16)
            make.width.greaterThanOrEqualTo(16)
        }
        badgeLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 0, left: 4, bottom: 0, right: 4))
        }
    }

    lazy var avatarImageView: AvatarView = {
        let view = AvatarView()
        view.isHidden = true
        return view
    }()

    lazy var redCricleView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage.circularImage(with: .error6, size: .init(width: 6, height: 6))
        imageView.isHidden = true
        return imageView
    }()

    lazy var badgeView: UIView = {
        let view = UIView()
        view.backgroundColor = .error6
        view.isHidden = true
        return view
    }()

    lazy var badgeLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodySmall)
        label.textColor = .white100
        label.textAlignment = .center
        label.isHidden = true
        return label
    }()
}
