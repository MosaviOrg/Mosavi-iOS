//
//  MomentsMessageLikesCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class MomentsMessageLikesCell: MomentsMessageBaseCell {
    func updateUI(with model: MomentsMessageLikesModel) {
        super.updateUI(with: model)
    }

    override func setupSubviews() {
        super.setupSubviews()
        containerView.addSubview(likesIcon)
    }

    override func buildConstraints() {
        super.buildConstraints()
        likesIcon.snp.makeConstraints { make in
            make.left.equalToSuperview()
            make.centerY.equalToSuperview()
            make.size.equalTo(MomentsMessageBaseUI.likesIconSize)
        }
    }

    lazy var likesIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.image = .momentsLikeIconBlue
        return imageView
    }()
}
