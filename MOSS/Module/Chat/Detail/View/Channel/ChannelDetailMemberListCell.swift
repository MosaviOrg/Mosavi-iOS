//
//  ChannelDetailMemberListCell.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossClientDB
import MossClientRelay
import MossKit
import MossNostrKit
import SDWebImage
import SnapKit

enum ChannelDetailMemberItemType: CaseIterable {
    case user
    case add
    case remove

    var cellClass: BaseCollectionViewCell.Type {
        switch self {
        case .user:
            return ChannelDetailMemberListUserCell.self
        case .add, .remove:
            return ChannelDetailMemberListFunctionCell.self
        }
    }

    var cellIdentifier: String {
        return cellClass.cellIdentifier
    }

    var cellHeight: CGFloat {
        return ChannelDetailMemberCell.memberItemHeight
    }

    var cellWidth: CGFloat {
        return 48.0
    }
}

class ChannelDetailMemberListFunctionCell: BaseCollectionViewCell {
    var cellType: ChannelDetailMemberItemType = .add {
        didSet {
            updateUI()
        }
    }

    private func updateUI() {
        switch cellType {
        case .add:
            avatarView.image = .groupMemberAdd
        case .remove:
            avatarView.image = .groupMemberRemove
        default:
            avatarView.image = nil
        }
    }

    override func setupSubviews() {
        contentView.addSubview(avatarView)
    }

    override func buildConstraints() {
        avatarView.snp.makeConstraints { make in
            make.width.height.equalTo(48.0)
            make.top.centerX.equalToSuperview()
        }
    }

    lazy var avatarView: UIImageView = {
        return UIImageView()
    }()
}

class ChannelDetailMemberListUserCell: BaseCollectionViewCell {
    deinit {
        removeMetadataObserver()
    }

    private(set) var channelId: String?
    private(set) var userPubkey: String?
    func update(channelId: String?, userPubkey: String?) {
        self.channelId = channelId
        self.userPubkey = userPubkey
        updateUI()
    }

    private func updateUI() {
        guard let channelId, let userPubkey else {
            removeMetadataObserver()
            return
        }
        nameLabel.text = ChannelMemberOpr.shared.findChannelUserName(channelId: channelId, pubkey: userPubkey)
        let userEntity = UserMetadataOpr.shared.find(pubkey: userPubkey)
        avatarView.sd_setImage(with: userEntity?.pictureURL, placeholderImage: .defaultAvatar)
        metadataFetchQueue.add(pubkey: userPubkey, lastFetchAt: userEntity?.lastFetchAt)
        addMetadataObserver()
    }

    private func addMetadataObserver() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(userMetadataEntityDidUpserted(_:)),
            name: .UserMetadataEntityDidUpserted,
            object: nil
        )
    }

    private func removeMetadataObserver() {
        NotificationCenter.default.removeObserver(self, name: .UserMetadataEntityDidUpserted, object: nil)
    }

    @objc private func userMetadataEntityDidUpserted(_ notification: Notification) {
        guard let pubkey = notification.object as? String, pubkey == userPubkey else {
            return
        }
        DispatchQueue.asyncMain { [weak self] in
            self?.updateUI()
        }
    }

    override func setupSubviews() {
        contentView.addSubview(avatarView)
        contentView.addSubview(nameLabel)
    }

    override func buildConstraints() {
        avatarView.snp.makeConstraints { make in
            make.width.height.equalTo(48.0)
            make.top.centerX.equalToSuperview()
        }
        nameLabel.snp.makeConstraints { make in
            make.width.equalTo(avatarView)
            make.bottom.centerX.equalToSuperview()
        }
    }

    lazy var avatarView: UIImageView = {
        let imageView = UIImageView()
        imageView.layer.cornerRadius = 4.0
        imageView.layer.masksToBounds = true
        return imageView
    }()

    lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodySmall)
        label.textColor = .textColorPrimary
        label.numberOfLines = 1
        label.textAlignment = .center
        return label
    }()
}
