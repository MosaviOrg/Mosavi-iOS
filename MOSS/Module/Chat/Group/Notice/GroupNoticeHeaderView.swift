//
//  GroupNoticeHeaderView.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossClientDB
import MossKit
import SnapKit
import SDWebImage

class GroupNoticeHeaderView: BaseView {

    let groupEntity: GroupMetadataEntity
    init(groupEntity: GroupMetadataEntity) {
        self.groupEntity = groupEntity
        super.init(frame: .zero)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public func updateUI(notice: GroupNotice.Notice) {
        let userEntity = UserMetadataOpr.shared.find(pubkey: notice.author)
        let memberEntity = GroupMemberOpr.shared.find(groupId: groupEntity.id, pubkey: notice.author)
        avatarImageView.sd_setImage(with: userEntity?.pictureURL, placeholderImage: .defaultAvatar)
        if let userAlias = userEntity?.alias, userAlias.count > 0 {
            nameLabel.text = userAlias
        } else if let memberAlias = memberEntity?.alias, memberAlias.count > 0 {
            nameLabel.text = memberAlias
        } else {
            nameLabel.text = userEntity?.aliasUserName
        }

        let createdAt = notice.createdAt
        let date = Date(timeIntervalSince1970: TimeInterval(createdAt))
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy.MM.dd HH:mm" // Set the date format
        dateFormatter.locale = Locale.current // Format according to the current locale

        let formattedDate = dateFormatter.string(from: date)
        timeLabel.text = formattedDate
    }

    // MARK: UI

    override func setupSubviews() {
        addSubview(avatarImageView)
        addSubview(labelView)
        labelView.addSubview(nameLabel)
        labelView.addSubview(timeLabel)
        addSubview(bottomLine)
    }

    override func buildConstraints() {
        avatarImageView.snp.makeConstraints { make in
            make.width.height.equalTo(ChatBaseUI.Notice.avatarWH)
            make.left.centerY.equalToSuperview()
        }
        labelView.snp.makeConstraints { make in
            make.left.equalTo(avatarImageView.snp.right).offset(16.0)
            make.right.equalToSuperview()
            make.top.equalTo(nameLabel.snp.top)
            make.bottom.equalTo(timeLabel.snp.bottom)
            make.centerY.equalToSuperview()
        }
        nameLabel.snp.makeConstraints { make in
            make.left.top.right.equalToSuperview()
            make.bottom.equalTo(timeLabel.snp.top).offset(-4)
        }
        timeLabel.snp.makeConstraints { make in
            make.left.bottom.right.equalToSuperview()
            make.top.equalTo(nameLabel.snp.bottom).offset(4)
        }
        bottomLine.snp.makeConstraints { make in
            make.left.bottom.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    lazy var avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.layer.cornerRadius = 4.0
        imageView.layer.masksToBounds = true
        return imageView
    }()

    lazy var labelView: UIView = {
        return UIView()
    }()

    lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.textColor = .textColorPrimary
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.numberOfLines = 1
        return label
    }()

    lazy var timeLabel: UILabel = {
        let label = UILabel()
        label.textColor = .textColorPrimary
        label.font = .pingFangRegular(ofSize: .bodySmall)
        label.numberOfLines = 1
        return label
    }()

    lazy var bottomLine: UIView = {
        let view = UIView()
        view.backgroundColor = .componentStroke
        return view
    }()
}
