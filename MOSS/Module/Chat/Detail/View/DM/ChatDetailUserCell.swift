//
//  ChatDetailUserCell.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossClientDB
import UIKit
import SnapKit
import SDWebImage
import MossKit

class ChatDetailUserCell: BaseTableViewCell, ChatDetailCellProtocol {

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorContainer
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    weak var delegate: ChatDetailCellDelegate?
    var cellType: ChatDetailCellType?

    var userEntity: UserMetadataEntity?
    func updateUser(userEntity: UserMetadataEntity?) {
        self.userEntity = userEntity
        if let userEntity {
            avatarView.sd_setImage(with: userEntity.pictureURL, placeholderImage: .defaultAvatar)
            nameLabel.text = userEntity.aliasUserName
        } else {
            avatarView.image = nil
            nameLabel.text = nil
        }
    }

    // MARK: UI
    override func setupSubviews() {
        contentView.addSubview(userView)
        userView.addSubview(avatarView)
        userView.addSubview(nameLabel)
        contentView.addSubview(addButton)
    }

    override func buildConstraints() {
        userView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(ChatDetailBaseUI.User.avatarTBOffset)
            make.bottom.equalToSuperview().inset(ChatDetailBaseUI.User.avatarTBOffset)
            make.left.equalToSuperview().offset(ChatDetailBaseUI.User.avatarLROffset + 8)
            make.width.equalTo(ChatDetailBaseUI.User.avatarWH)
        }
        avatarView.snp.makeConstraints { make in
            make.width.height.equalTo(ChatDetailBaseUI.User.avatarWH)
            make.top.centerX.equalToSuperview()
        }
        nameLabel.snp.makeConstraints { make in
            make.width.equalTo(avatarView).inset(-4)
            make.bottom.centerX.equalToSuperview()
        }
        addButton.snp.makeConstraints { make in
            make.top.equalTo(userView)
            make.left.equalTo(userView.snp.right).offset(ChatDetailBaseUI.User.avatarLROffset)
            make.width.height.equalTo(ChatDetailBaseUI.User.avatarWH)
        }
    }

    lazy var userView: UIView = {
        let view = UIView()
        let tap = UITapGestureRecognizer.gestureRecognizer { [weak self] _ in
            if let pubkey = self?.userEntity?.pubkey {
                self?.delegate?.didTapMember(pubkey: pubkey)
            }
        }
        view.addGestureRecognizer(tap)
        return view
    }()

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

    lazy var addButton: CustomButton = {
        let button = CustomButton()
        button.image = .groupMemberAdd
        button.addActionBlock { [weak self] _ in
            self?.delegate?.didTapAddMember()
        }
        return button
    }()
}
