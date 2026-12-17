//
//  ChatSelectBottomCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class ChatSelectBottomCell: BaseCollectionViewCell {

    var item: ChatSelectBottomItem? {
        didSet {
            updateUI()
        }
    }

    var deleteAction: ((ChatSelectBottomItem) -> Void)?

    func updateUI() {
        switch item?.bottomChatType {
        case .dm:
            imageView.avatarURL = item?.bottomAvatarURL
        case .channel:
            imageView.channelAvatarURL = item?.bottomAvatarURL
        case .group:
            imageView.groupAvatarURL = item?.bottomAvatarURL
        default:
            imageView.setLocalImage(nil, scene: .user)
        }
    }

    @objc private func deleteButtonTapped() {
        guard let item else { return }
        deleteAction?(item)
    }

    // MARK: - UI

    override func setupSubviews() {
        contentView.addSubview(imageView)
        contentView.addSubview(deleteButton)
    }

    override func buildConstraints() {
        imageView.snp.makeConstraints { make in
            make.width.height.equalTo(ChatBaseUI.Member.avatarWH)
            make.left.equalToSuperview()
            make.centerY.equalToSuperview()
        }
        deleteButton.snp.makeConstraints { make in
            make.centerX.equalTo(imageView.snp.right)
            make.centerY.equalTo(imageView.snp.top)
            make.width.height.equalTo(10.0)
        }
    }

    lazy var imageView: AvatarView = {
        let imageView = AvatarView()
        return imageView
    }()

    lazy var deleteButton: CustomButton = {
        let button = CustomButton()
        button.image = .groupMemberDelete10
        button.hitTestEdgeInsets = .init(top: -8, left: -8, bottom: -8, right: -8)
        button.addTarget(self, action: #selector(deleteButtonTapped), for: .touchUpInside)
        return button
    }()
}
