//
//  MomentsFeedPostLikesView.swift
//  MOSS
//

import MossClientUI
import SnapKit
import UIKit
import YYText

class MomentsFeedPostLikesView: BaseView {
    var likesModel: MomentsPostLikesModel?

    func updateUI(with likesModel: MomentsPostLikesModel) {
        self.likesModel = likesModel
        updateTextLabel(with: likesModel)
    }

    func showSeparatorLine(_ show: Bool) {
        separatorLine.isHidden = !show
    }

    private func updateTextLabel(with likesModel: MomentsPostLikesModel) {
        if textLabel.attributedText != likesModel.attributedText {
            textLabel.attributedText = likesModel.attributedText
        }
    }

    // MARK: - view
    override func setupSubviews() {
        backgroundColor = .bgColorBottomBackground
        addSubview(likesIcon)
        addSubview(textLabel)
        addSubview(separatorLine)
    }

    override func buildConstraints() {
        likesIcon.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(MomentsPostBaseUI.Likes.contentPadding + 2)
            make.left.equalToSuperview().offset(MomentsPostBaseUI.Likes.contentPadding)
            make.size.equalTo(MomentsPostBaseUI.Likes.likesIconSize)
        }
        textLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(MomentsPostBaseUI.Likes.contentPadding)
            make.left.equalTo(likesIcon.snp.right).offset(MomentsPostBaseUI.Likes.contentPadding)
            make.right.equalToSuperview().inset(MomentsPostBaseUI.Likes.contentPadding)
            make.bottom.equalToSuperview().inset(MomentsPostBaseUI.Likes.contentPadding)
        }
        separatorLine.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    lazy var likesIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.image = .momentsLikeIconBlue
        return imageView
    }()

    lazy var textLabel: YYLabel = {
        let label = YYLabel()
        label.numberOfLines = 0
        label.lineBreakMode = .byCharWrapping

        label.textVerticalAlignment = .top
        // Fixes flicker when the text is re-rendered
        label.displaysAsynchronously = false

        return label
    }()

    lazy var separatorLine: UIView = {
        let view = UIView()
        view.backgroundColor = .componentStroke
        view.isHidden = true
        return view
    }()
}
