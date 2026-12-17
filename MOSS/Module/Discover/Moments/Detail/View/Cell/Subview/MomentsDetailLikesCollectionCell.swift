//
//  MomentsDetailLikesCollectionCell.swift
//  MOSS
//

import MossClientUI
import SnapKit
import MossKit

class MomentsDetailLikeAvatarCell: BaseCollectionViewCell {

    static let cellSize = CGSize(width: MomentsPostBaseUI.Likes.avatarSize,
                                 height: MomentsPostBaseUI.Likes.avatarSize)

    func updateUI(avatarUrl: String) {
        let url = URL(string: avatarUrl)
        avatarView.avatarURL = url
    }

    override func setupSubviews() {
        contentView.addSubview(avatarView)
    }

    override func buildConstraints() {
        avatarView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    lazy var avatarView: AvatarView = {
        return AvatarView()
    }()
}

class MomentsDetailLikeMoreCell: BaseCollectionViewCell {

    static var cellSize: CGSize {
        let width = MomentsPostBaseUI.Likes.avatarSize * 2.0 + MomentsPostBaseUI.Likes.avatarSpacing
        let height = MomentsPostBaseUI.Likes.avatarSize
        return CGSize(width: width, height: height)
    }

    func updateUI(count: Int) {
        moreLabel.text = "+\(count)"
    }

    override func setupSubviews() {
        contentView.addSubview(backView)
        backView.addSubview(moreLabel)
    }

    override func buildConstraints() {
        backView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        moreLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    lazy var backView: UIView = {
        let view = UIView()
        view.backgroundColor = .componentStroke
        view.layer.cornerRadius = 4.0
        view.layer.masksToBounds = true
        return view
    }()

    lazy var moreLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textColor = .textColorPlaceholder
        label.numberOfLines = 1
        label.textAlignment = .center
        label.adjustsFontSizeToFitWidth = true
        return label
    }()
}
