//
//  ContactTabMultiSelectUserCell.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossClientDB
import MossClientRelay
import MossKit
import MossNostrKit
import SnapKit
import SDWebImage

class ContactTabMultiSelectUserCell: BaseTableViewCell {

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        normalColor = .bgColorContainer
        highlightedColor = .bgColorContainerActive
        selectionStyle = .none
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        removeObserver()
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        contactEntity = nil
    }

    var contactEntity: ContactEntity? {
        didSet {
            updateUI()
        }
    }

    var isLastUser: Bool = false {
        didSet {
            separatorLine.snp.remakeConstraints { make in
                make.left.equalTo(isLastUser ? selectImageView : nameLabel)
                make.bottom.right.equalToSuperview()
                make.height.equalTo(UIDevice.onePixel)
            }
        }
    }

    func didSelectedCell() {
        contactEntity?.reverseMultiSelectState()
        updateUI()
    }

    private func updateUI() {
        if let contactEntity {
            updateUI(contactEntity: contactEntity)
        }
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
        updateState(contactEntity: contactEntity)
        addObserver()
    }

    private func updateState(contactEntity: ContactEntity) {
        switch contactEntity.multiSelectState {
        case .disable:
            selectImageView.image = .groupMemberUnselect
            contentView.alpha = SettingsServiceInstance.isDarkInterfaceStyle ? 0.5 : 0.3
        case .unselect:
            selectImageView.image = .groupMemberUnselect
            contentView.alpha = 1.0
        case .select:
            selectImageView.image = .groupMemberSelect
            contentView.alpha = 1.0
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
        guard let pubkey = notification.object as? String,
              contactEntity?.pubkey == pubkey else {
            return
        }
        // Only refresh ui when notification pubkey matched
        DispatchQueue.asyncMain { [weak self] in
            self?.updateUI()
        }
    }

    // MARK: - UI

    override func setupSubviews() {
        contentView.addSubview(selectImageView)
        contentView.addSubview(avatarImageView)
        contentView.addSubview(nameLabel)
        contentView.addSubview(separatorLine)
    }

    override func buildConstraints() {
        selectImageView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(ContactTabBaseUI.contentLeftOffset)
            make.width.height.equalTo(20)
            make.centerY.equalToSuperview()
        }
        avatarImageView.snp.makeConstraints { make in
            make.left.equalTo(selectImageView.snp.right).offset(ContactTabBaseUI.contentLeftOffset)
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

    lazy var selectImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .groupMemberUnselect
        return imageView
    }()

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
