//
//  MomentsPostInfoView.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit
import SDWebImage
import SnapKit

class MomentsPostInfoView: BaseView {
    private var model: MomentsPostModel?

    func updateUI(with model: MomentsPostModel) {
        self.model = model
        nameLabel.text = model.userModel?.userName
        avatarImageView.avatarURL = model.userModel?.avatarURL
        timeLabel.text = model.relativeTimeString
#if DEBUG
        postIdLabel.text = "ID: \(model.postID)"
#endif
    }

    // MARK: - Tap Handlers

    @objc private func avatarTapped() {
        pushContactProfile()
    }

    @objc private func nameTapped() {
        pushContactProfile()
    }

    private func pushContactProfile() {
        if let pubkey = model?.pubkey {
            ContactServiceInstance()?.pushContactProfile(with: pubkey)
        }
    }

    override func setupSubviews() {
        super.setupSubviews()
        addSubview(avatarImageView)
        addSubview(nameLabel)
        addSubview(timeLabel)
#if DEBUG
        addSubview(postIdLabel)
#endif
    }

    override func buildConstraints() {
        super.buildConstraints()

        avatarImageView.snp.makeConstraints { make in
            make.left.equalToSuperview()
            make.top.equalToSuperview()
            make.size.equalTo(MomentsPostBaseUI.avatarSize)
        }

        nameLabel.snp.makeConstraints { make in
            make.left.equalTo(avatarImageView.snp.right).offset(MomentsPostBaseUI.avatarPaddingR)
            make.right.lessThanOrEqualToSuperview()
            make.top.equalTo(avatarImageView)
            make.height.equalTo(MomentsPostBaseUI.avatarSize / 2)
        }

        timeLabel.snp.makeConstraints { make in
            make.left.equalTo(nameLabel)
            make.bottom.equalTo(avatarImageView)
            make.height.equalTo(MomentsPostBaseUI.avatarSize / 2)
        }
#if DEBUG
        postIdLabel.snp.makeConstraints { make in
            make.left.equalTo(timeLabel.snp.right).offset(MomentsPostBaseUI.commonPadding)
            make.top.equalTo(timeLabel.snp.top)
            make.right.lessThanOrEqualToSuperview()
            make.height.equalTo(MomentsPostBaseUI.avatarSize / 2)
        }
#endif // DEBUG
    }

    lazy var avatarImageView: AvatarView = {
        let view = AvatarView()
        let avatarTapGesture = UITapGestureRecognizer(target: self, action: #selector(avatarTapped))
        view.addGestureRecognizer(avatarTapGesture)
        view.isUserInteractionEnabled = true

        return view
    }()

    lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorMoments

        let nameTapGesture = UITapGestureRecognizer(target: self, action: #selector(nameTapped))
        label.addGestureRecognizer(nameTapGesture)
        label.isUserInteractionEnabled = true

        return label
    }()

    lazy var timeLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textColor = .textColorPlaceholder
        return label
    }()

    lazy var postIdLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textColor = .textColorPlaceholder
        let tap = UITapGestureRecognizer.gestureRecognizer { [weak self] _ in
            guard let self else { return }
            guard let model else { return }
            let title = "\(type(of: model)) Debug Info"
            let message: String?
            if model.isLocalPost {
                let postEntity = PostOpr.shared.findLocalPost(localPostID: model.postID)
                message = postEntity?.description
            } else {
                let postEntity = PostOpr.shared.findPost(id: model.postID, pubkey: model.pubkey)
                message = postEntity?.description
            }
            MSSheet.showDebugCopySheet(title: title, message: message)
        }
        label.addGestureRecognizer(tap)
        label.isUserInteractionEnabled = true
        return label
    }()
}
