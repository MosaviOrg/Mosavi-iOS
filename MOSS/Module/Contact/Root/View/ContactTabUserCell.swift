//
//  ContactTabUserCell.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossClientDB
import MossClientRelay
import UIKit
import SnapKit
import SDWebImage
import MossNostrKit

class ContactTabUserCell: BaseTableViewCell {

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        normalColor = .bgColorContainer
        highlightedColor = .bgColorContainerActive
        selectionStyle = .none
        addObserver()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        removeObserver()
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        userMetadata = nil
        contactEntity = nil
        teamEntity = nil
    }

    // For block list
    var userMetadata: UserMetadataEntity? {
        didSet {
            updateUI()
        }
    }

    // For contact list
    var contactEntity: ContactEntity? {
        didSet {
            updateUI()
        }
    }

    // For contact list team user
    var teamEntity: ServerMetadataEntity? {
        didSet {
            updateUI()
        }
    }

    var isLastUser: Bool = false {
        didSet {
            separatorLine.snp.remakeConstraints { make in
                make.left.equalTo(isLastUser ? avatarImageView : nameLabel)
                make.bottom.right.equalToSuperview()
                make.height.equalTo(UIDevice.onePixel)
            }
        }
    }

    private func updateUI() {
        nameLabel.textColor = .textColorSecondary
        if let userMetadata {
            updateUI(userMetadata: userMetadata)
        } else if let contactEntity {
            updateUI(contactEntity: contactEntity)
        } else if let teamEntity {
            updateUI(teamEntity: teamEntity)
        } else {
            avatarImageView.image = .defaultAvatar
            nameLabel.text = nil
        }
    }

    private func updateUI(userMetadata: UserMetadataEntity) {
        avatarImageView.sd_setImage(with: userMetadata.pictureURL, placeholderImage: .defaultAvatar)
        nameLabel.text = userMetadata.aliasUserName
        metadataFetchQueue.add(pubkey: userMetadata.pubkey, lastFetchAt: userMetadata.lastFetchAt)
    }

    private func updateUI(contactEntity: ContactEntity) {
        if let userEntity = UserMetadataOpr.shared.find(pubkey: contactEntity.pubkey) {
            avatarImageView.sd_setImage(with: userEntity.pictureURL, placeholderImage: .defaultAvatar)
            nameLabel.text = userEntity.aliasUserName
            // Try to fetch user metadata entity
            metadataFetchQueue.add(pubkey: contactEntity.pubkey, lastFetchAt: userEntity.lastFetchAt)
        } else {
            avatarImageView.image = .defaultAvatar
            nameLabel.text = NostrUtils.shortenPubkey(contactEntity.pubkey)
            // Try to fetch user metadata entity
            metadataFetchQueue.add(pubkey: contactEntity.pubkey)
        }
    }

    private func updateUI(teamEntity: ServerMetadataEntity) {
        avatarImageView.sd_setImage(with: teamEntity.avatarURL, placeholderImage: .appTeam)
        nameLabel.text = teamEntity.name
        if let nameColor = teamEntity.nameColor {
            nameLabel.textColor = UIColor.color(hexString: nameColor)
        }
    }

    // MARK: Observer
    private func addObserver() {
        NotificationCenter.default.addObserver(self, selector: #selector(userEntityDidUpdate(notification:)), name: .UserMetadataEntityDidUpserted, object: nil)
    }

    private func removeObserver() {
        NotificationCenter.default.removeObserver(self, name: .UserMetadataEntityDidUpserted, object: nil)
    }

    @objc private func userEntityDidUpdate(notification: Notification) {
        if let pubkey = notification.object as? String {
            // Only refresh ui when notification pubkey matched
            if contactEntity?.pubkey == pubkey || userMetadata?.pubkey == pubkey {
                DispatchQueue.asyncMain { [weak self] in
                    self?.updateUI()
                }
            }
        }
    }

    // MARK: UI
    override func setupSubviews() {
        contentView.addSubview(avatarImageView)
        contentView.addSubview(nameLabel)
        contentView.addSubview(separatorLine)
    }

    override func buildConstraints() {
        avatarImageView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(ContactTabBaseUI.contentLeftOffset)
            make.width.height.equalTo(ContactTabBaseUI.userAvatarWH)
            make.centerY.equalToSuperview()
        }
        nameLabel.snp.makeConstraints { make in
            make.left.equalTo(avatarImageView.snp.right).offset(ContactTabBaseUI.contentLeftOffset)
            make.right.equalToSuperview().offset(-ContactTabBaseUI.contentLeftOffset * 2.0)
            make.centerY.equalToSuperview()
        }
        separatorLine.snp.makeConstraints { make in
            make.left.equalTo(nameLabel)
            make.bottom.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    lazy var avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.layer.cornerRadius = 4.0
        imageView.layer.masksToBounds = true
        return imageView
    }()

    lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorSecondary
        return label
    }()
}
