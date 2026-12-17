//
//  NewFriendsUserCell.swift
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

class NewFriendsUserCell: BaseTableViewCell {

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorContainer
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    deinit {
        removeObserver()
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        applyEntity = nil
    }
    
    var applyEntity: ContactApplyEntity? {
        didSet {
            updateUI()
        }
    }
    
    var isLastUser: Bool = false {
        didSet {
            separatorLine.snp.remakeConstraints { make in
                make.left.equalTo(isLastUser ? avatarImageView : labelContent)
                make.bottom.right.equalToSuperview()
                make.height.equalTo(UIDevice.onePixel)
            }
        }
    }
    
    private func updateUI() {
        if let applyEntity {
            applyIcon.isHidden = applyEntity.direction == .fromOther
            applyStateLabel.text = applyEntity.stateDisplayText
            applyStateLabel.textColor = applyEntity.stateDisplayColor
            applyStateLabel.snp.updateConstraints { make in
                make.width.equalTo(applyStateLabel.intrinsicContentSize.width)
            }
            if let userEntity = UserMetadataOpr.shared.find(pubkey: applyEntity.pubkey) {
                avatarImageView.sd_setImage(with: userEntity.pictureURL, placeholderImage: .defaultAvatar)
                nameLabel.text = userEntity.aliasUserName
                descLabel.text = applyEntity.displayReplyText(userEntity: userEntity)
                metadataFetchQueue.add(pubkey: applyEntity.pubkey, lastFetchAt: userEntity.lastFetchAt)
            } else {
                nameLabel.text = NostrUtils.shortenPubkey(applyEntity.pubkey)
                descLabel.text = applyEntity.displayReplyText()
                metadataFetchQueue.add(pubkey: applyEntity.pubkey)
            }
            addObserver()
        } else {
            avatarImageView.image = .defaultAvatar
            nameLabel.text = nil
            descLabel.text = nil
            applyIcon.isHidden = true
            applyStateLabel.text = nil
            removeObserver()
        }
    }
    
    // MARK: Observer
    private func addObserver() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(userEntityDidUpdate(notification:)),
            name: .UserMetadataEntityDidUpserted,
            object: nil)
    }

    private func removeObserver() {
        NotificationCenter.default.removeObserver(self, name: .UserMetadataEntityDidUpserted, object: nil)
    }

    @objc private func userEntityDidUpdate(notification: Notification) {
        if let pubkey = notification.object as? String, pubkey == applyEntity?.pubkey {
            // Only refresh ui when notification pubkey matched
            DispatchQueue.asyncMain { [weak self] in
                self?.updateUI()
            }
        }
    }
    
    // MARK: UI
    override func setupSubviews() {
        contentView.addSubview(avatarImageView)
        contentView.addSubview(labelContent)
        labelContent.addSubview(nameLabel)
        labelContent.addSubview(descLabel)
        contentView.addSubview(applyIcon)
        contentView.addSubview(applyStateLabel)
        contentView.addSubview(separatorLine)
    }
    
    override func buildConstraints() {
        avatarImageView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(NewFriendsBaseUI.userOffset)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(NewFriendsBaseUI.userAvatarWH)
        }
        labelContent.snp.makeConstraints { make in
            make.left.equalTo(avatarImageView.snp.right).offset(NewFriendsBaseUI.userOffset)
            make.right.equalTo(applyIcon.snp.left).offset(-4)
            make.centerY.equalToSuperview()
        }
        nameLabel.snp.makeConstraints { make in
            make.left.top.right.equalToSuperview()
            make.bottom.equalTo(descLabel.snp.top).offset(-4)
        }
        descLabel.snp.makeConstraints { make in
            make.left.right.bottom.equalToSuperview()
        }
        applyStateLabel.snp.makeConstraints { make in
            make.width.equalTo(0)
            make.right.equalToSuperview().inset(NewFriendsBaseUI.userOffset)
            make.centerY.equalTo(nameLabel)
        }
        applyIcon.snp.makeConstraints { make in
            make.right.equalTo(applyStateLabel.snp.left)
            make.centerY.equalTo(applyStateLabel)
            make.width.height.equalTo(NewFriendsBaseUI.userIconWH)
        }
        separatorLine.snp.makeConstraints { make in
            make.left.equalTo(labelContent)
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
    lazy var labelContent: UIView = {
        return UIView()
    }()
    lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorSecondary
        return label
    }()
    lazy var descLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodySmall)
        label.textColor = .textColorPrimary
        return label
    }()
    lazy var applyIcon: UIImageView = {
        return UIImageView(image: .newFriendsApply)
    }()
    lazy var applyStateLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodySmall)
        label.textColor = .textColorPlaceholder
        label.textAlignment = .right
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        return label
    }()
}
