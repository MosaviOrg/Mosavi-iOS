//
//  GroupChatMemberListUserCell.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossClientDB
import MossClientRelay
import Foundation
import MossNostrKit
import SDWebImage
import SnapKit

class GroupChatMemberListUserCell: BaseCollectionViewCell {
    deinit {
        removeMetadataObserver()
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private(set) var groupId: String?
    private(set) var userPubkey: String?
    func update(groupId: String?, userPubkey: String?) {
        self.groupId = groupId
        self.userPubkey = userPubkey
        updateUI()
    }

    private func updateUI() {
        guard let groupId, let userPubkey else {
            removeMetadataObserver()
            return
        }
        let memberEntity = GroupMemberOpr.shared.find(groupId: groupId, pubkey: userPubkey)
        let userEntity = UserMetadataOpr.shared.find(pubkey: userPubkey)
        if let userAlias = userEntity?.alias, userAlias.count > 0 {
            nameLabel.text = userAlias
        } else if let memberAlias = memberEntity?.alias, memberAlias.count > 0 {
            nameLabel.text = memberAlias
        } else {
            nameLabel.text = userEntity?.userName ?? NostrUtils.shortenPubkey(userPubkey)
        }
        avatarView.sd_setImage(with: userEntity?.pictureURL, placeholderImage: .defaultAvatar)
        metadataFetchQueue.add(pubkey: userPubkey, lastFetchAt: userEntity?.lastFetchAt)
        addMetadataObserver()
    }

    // MARK: Observer

    private func addMetadataObserver() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(userMetadataEntityDidUpserted(_:)),
            name: .UserMetadataEntityDidUpserted,
            object: nil)
    }

    private func removeMetadataObserver() {
        NotificationCenter.default.removeObserver(self, name: .UserMetadataEntityDidUpserted, object: nil)
    }

    @objc private func userMetadataEntityDidUpserted(_ notification: Notification) {
        guard let pubkey = notification.object as? String else {
            return
        }
        if pubkey == userPubkey {
            DispatchQueue.asyncMain {
                self.updateUI()
            }
        }
    }

    // MARK: UI

    override func setupSubviews() {
        contentView.addSubview(avatarView)
        contentView.addSubview(nameLabel)
    }

    override func buildConstraints() {
        avatarView.snp.makeConstraints { make in
            make.width.height.equalTo(ChatBaseUI.Detail.avatarWH)
            make.top.centerX.equalToSuperview()
        }
        nameLabel.snp.makeConstraints { make in
            make.width.equalTo(avatarView).inset(-4)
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
