//
//  MomentsContentActionView.swift
//  MOSS
//

import MossClientUI
import SnapKit
import MossKit
import Lottie

class MomentsPostActionView: BaseView {

    var commentAction: (() -> Void)?
    var likeAction: (() -> Void)?
    var unlikeAction: (() -> Void)?
    var deleteAction: (() -> Void)?

    func updateUI(with model: MomentsPostModel) {
        isLiked = model.likesModel.isLiked
        commentButton.configuration = commentButtonConfig
        disableActions = model.isLocalPost
        deleteButton.isHidden = !model.isSelf
    }

    var isLiked: Bool = false {
        didSet {
            likeButton.configuration = likeButtonConfig
        }
    }

    var disableActions: Bool = false {
        didSet {
            likeButton.isEnabled = !disableActions
            likeButton.alpha = disableActions ? 0.4 : 1.0
            commentButton.isEnabled = !disableActions
            commentButton.alpha = disableActions ? 0.4 : 1.0
        }
    }

    func playLikeAnimation() {
        guard let filePath = Bundle.main.path(forResource: "like", ofType: "json"),
              let containerView = likeButton.window,
              let imageView = likeButton.imageView else {
            return
        }

        likeButton.layoutIfNeeded()
        let animationView = LottieAnimationView(filePath: filePath)
        animationView.bounds.size = CGSize(width: 24, height: 24)
        animationView.center = imageView.convert(
            CGPoint(x: imageView.bounds.midX, y: imageView.bounds.midY),
            to: containerView
        )
        animationView.contentMode = .scaleAspectFit
        animationView.isUserInteractionEnabled = false
        containerView.addSubview(animationView)
        animationView.play { [weak animationView] _ in
            animationView?.removeFromSuperview()
        }
    }

    // MARK: - Subviews

    override func setupSubviews() {
        super.setupSubviews()
        addSubview(likeButton)
        addSubview(commentButton)
        addSubview(deleteButton)
    }

    private let buttonSpacing: CGFloat = 22.0
    override func buildConstraints() {
        super.buildConstraints()

        commentButton.snp.makeConstraints { make in
            make.left.equalToSuperview()
            make.centerY.equalToSuperview()
            make.height.equalTo(MomentsPostBaseUI.Actions.contentHeight)
        }

        likeButton.snp.makeConstraints { make in
            make.left.equalTo(commentButton.snp.right).offset(buttonSpacing)
            make.centerY.equalToSuperview()
            make.height.equalTo(MomentsPostBaseUI.Actions.contentHeight)
        }

        deleteButton.snp.makeConstraints { make in
            make.left.equalTo(likeButton.snp.right).offset(buttonSpacing)
            make.centerY.equalToSuperview()
            make.height.equalTo(MomentsPostBaseUI.Actions.contentHeight)
        }
    }

    private var commentButtonConfig: UIButton.Configuration {
        var config = UIButton.Configuration.plain()
        config.contentInsets = .init(top: 0, leading: 0, bottom: 0, trailing: 0)
        config.image = .momentsCommentIcon
        config.imagePadding = 8
        let attributes = AttributeContainer([NSAttributedString.Key.font: UIFont.pingFangRegular(ofSize: .bodySmall)])
        config.attributedTitle = AttributedString("moments_feed_post_comment_button_label".localized, attributes: attributes)
        config.baseForegroundColor = .textColorPlaceholder
        return config
    }

    lazy var commentButton: UIButton = {
        let button = UIButton()
        button.configuration = commentButtonConfig
        button.addActionBlock { [weak self] _ in
            guard let self = self else { return }
            self.commentAction?()
        }

        return button
    }()

    private var likeButtonConfig: UIButton.Configuration {
        var config = UIButton.Configuration.plain()
        config.contentInsets = .init(top: 0, leading: 0, bottom: 0, trailing: 0)
        config.image = isLiked ? .momentsLikeIconActive : .momentsLikeIcon
        config.imagePadding = 8
        let buttonTitle = isLiked ? "moments_feed_post_unlike_button_label".localized : "moments_feed_post_like_button_label".localized
        let attributes = AttributeContainer([NSAttributedString.Key.font: UIFont.pingFangRegular(ofSize: .bodySmall)])
        config.attributedTitle = AttributedString(buttonTitle, attributes: attributes)
        config.baseForegroundColor = .textColorPlaceholder
        return config
    }

    lazy var likeButton: UIButton = {
        let button = UIButton()
        button.configuration = likeButtonConfig
        button.addActionBlock { [weak self] _ in
            guard let self = self else { return }
            if self.isLiked {
                self.unlikeAction?()
            } else {
                self.likeAction?()
            }
        }
        return button
    }()

    lazy var deleteButton: CustomButton = {
        let button = CustomButton()
        button.image = .momentsPostDelete
        button.isHidden = true
        button.addActionBlock { [weak self] _ in
            guard let self = self else { return }
            self.deleteAction?()
        }
        return button
    }()
}
