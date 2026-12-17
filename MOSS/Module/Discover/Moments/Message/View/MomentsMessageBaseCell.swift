//
//  MomentsMessageBaseCell.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossKit
import SnapKit
import YYText

class MomentsMessageBaseCell: BaseTableViewCell {
    /// User to navigate to when the avatar is tapped
    var interactionPubkey: String?

    func updateUI(with model: MomentsMessageModel) {
        interactionPubkey = model.interactionPubkey
        avatarImageView.avatarURL = model.interactionUserModel?.avatarURL
        nameLabel.text = model.interactionUserModel?.userName
        timeLabel.text = model.interactionDateStr

        renderPostContent(with: model)
    }

    // MARK: - Post Content Rendering
    private func renderPostContent(with model: MomentsMessageModel) {
        if let firstMedia = model.mediaList.first {
            // render image or video
            var url: URL?
            switch firstMedia {
            case .image(let info):
                url = info.thumbnail ?? info.url
            case .video(let info):
                url = info.thumbnail ?? info.cover
            case .unknown:
                break
            }
            if let url {
                renderPostImage(with: url)
                return
            }
        }
        // render text default
        renderPostText(with: model.content)
    }

    private func renderPostImage(with url: URL) {
        let imageView = LoadingImageView(loadingAnimationFilePath: AppTool.resourceLoadingAnimationFilePath)
        imageView.layer.cornerRadius = 0.0
        imageView.setImage(with: MomentsMediaURLBuilder.displayURL(url))
        setupPostContainerView(view: imageView)
    }

    private func renderPostText(with text: String) {
        let label = YYLabel()
        label.font = .pingFangRegular(ofSize: .bodySmall)
        label.textColor = .textColorPlaceholder.resolvedAppearanceColor
        label.numberOfLines = 3
        label.textAlignment = .left
        label.textVerticalAlignment = .top

        label.text = text
        setupPostContainerView(view: label)
    }

    private func setupPostContainerView(view: UIView) {
        postContainerView.removeAllSubviews()
        postContainerView.addSubview(view)
        view.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    @objc private func avatarTapped() {
        if let pubkey = interactionPubkey {
            ContactServiceInstance()?.pushContactProfile(with: pubkey)
        }
    }

    // MARK: - Layout

    override func setupSubviews() {
        super.setupSubviews()
        highlightedColor = .bgColorContainerActive
        normalColor = .bgColorContainer
        contentView.addSubview(avatarImageView)
        contentView.addSubview(nameLabel)
        contentView.addSubview(timeLabel)
        contentView.addSubview(containerView)
        contentView.addSubview(postContainerView)
        contentView.addSubview(separatorLine)
    }

    override func buildConstraints() {
        super.buildConstraints()
        avatarImageView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(MomentsMessageBaseUI.commonPadding)
            make.top.equalToSuperview().offset(MomentsMessageBaseUI.commonPadding)
            make.size.equalTo(MomentsMessageBaseUI.avatarSize)
        }
        postContainerView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(MomentsMessageBaseUI.commonPadding)
            make.right.equalToSuperview().offset(-MomentsMessageBaseUI.commonPadding)
            make.width.height.equalTo(MomentsMessageBaseUI.postContainerSize)
        }
        nameLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(MomentsMessageBaseUI.commonPadding)
            make.left.equalTo(avatarImageView.snp.right).offset(8)
            make.right.equalTo(postContainerView.snp.left).offset(-8)
            make.height.equalTo(MomentsMessageBaseUI.nameLabelLineHeight)
        }
        timeLabel.snp.makeConstraints { make in
            make.bottom.equalToSuperview().offset(-MomentsMessageBaseUI.commonPadding)
            make.left.equalTo(nameLabel)
            make.right.equalTo(nameLabel)
            make.height.equalTo(MomentsMessageBaseUI.timeLabelLineHeight)
        }
        containerView.snp.makeConstraints { make in
            make.left.equalTo(nameLabel)
            make.right.equalTo(postContainerView.snp.left).offset(-8)
            make.top.equalTo(nameLabel.snp.bottom).offset(MomentsMessageBaseUI.containerSpacing)
            make.bottom.equalTo(timeLabel.snp.top).offset(-MomentsMessageBaseUI.containerSpacing)
        }
        separatorLine.snp.makeConstraints { make in
            make.left.equalTo(avatarImageView.snp.left)
            make.right.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    // MARK: - View

    lazy var avatarImageView: AvatarView = {
        let view = AvatarView()
        let avatarTapGesture = UITapGestureRecognizer(target: self, action: #selector(avatarTapped))
        view.addGestureRecognizer(avatarTapGesture)
        view.isUserInteractionEnabled = true

        return view
    }()

    lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyLarge)
        label.textColor = .textColorMoments

        return label
    }()

    lazy var timeLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodySmall)
        label.textColor = .textColorPlaceholder
        return label
    }()

    // MARK: - Container View
    /// Middle container for like or comment content
    lazy var containerView: UIView = {
        let view = UIView()
        return view
    }()

    // MARK: - Post View
    /// Right container for the main post content
    lazy var postContainerView: UIView = {
        let view = UIView()
        return view
    }()
}
