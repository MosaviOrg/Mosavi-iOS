//
//  MineTabHeaderCell.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import UIKit
import SnapKit
import SDWebImage

class MineTabHeaderCell: BaseTableViewCell {

    // MARK: Init
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorContainer
        setupSubviews()
        buildConstraints()
        updateUserInfo()
        addObserver()
   }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: Observer
    private func addObserver() {
        NotificationCenter.default.addObserver(self, selector: #selector(metadataDidChanged), name: .UserMetadataDidChangedNotification, object: nil)
    }
    
    @objc private func metadataDidChanged() {
        updateUserInfo()
    }
    
    // MARK: UI
    override func setupSubviews() {
        contentView.addSubview(avatarImageView)
        contentView.addSubview(labelContent)
        labelContent.addSubview(nameLabel)
        labelContent.addSubview(descLabel)
        contentView.addSubview(rightArrow)
        contentView.addSubview(separatorLine)
    }
    
    override func buildConstraints() {
        avatarImageView.snp.makeConstraints { make in
            make.height.width.equalTo(MineTabBaseUI.avatarWH)
            make.left.equalToSuperview().offset(MineTabBaseUI.contentLROffset)
            make.centerY.equalToSuperview()
        }
        labelContent.snp.makeConstraints { make in
            make.left.equalTo(avatarImageView.snp.right).offset(8)
            make.right.equalTo(rightArrow.snp.left)
            make.centerY.equalToSuperview()
        }
        nameLabel.snp.makeConstraints { make in
            make.left.top.equalToSuperview()
            make.right.equalTo(rightArrow.snp.left).offset(-4)
            make.bottom.equalTo(descLabel.snp.top).offset(-4)
        }
        descLabel.snp.makeConstraints { make in
            make.left.bottom.equalToSuperview()
            make.right.equalTo(rightArrow.snp.left).offset(-4)
        }
        rightArrow.snp.makeConstraints { make in
            make.width.height.equalTo(MineTabBaseUI.iconWH)
            make.centerY.equalToSuperview()
            make.right.equalToSuperview().inset(MineTabBaseUI.contentLROffset)
        }
        separatorLine.snp.makeConstraints { make in
            make.left.equalTo(avatarImageView)
            make.bottom.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }
    
    private func updateUserInfo() {
        guard let account = AccountServiceInstance()?.userAccount else { return }
        nameLabel.text = account.metadata?.userName
        descLabel.text = account.metadata?.about
        avatarImageView.sd_setImage(with: account.metadata?.pictureURL, placeholderImage: .defaultAvatar)
    }
    
    // MARK: Subview
    lazy var avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.layer.cornerRadius = 8.0
        imageView.layer.masksToBounds = true
        return imageView
    }()
    lazy var labelContent: UIView = {
        return UIView()
    }()
    lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleExtraLarge)
        label.textColor = .textColorSecondary
        return label
    }()
    lazy var descLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textColor = .textColorPrimary
        return label
    }()
    lazy var rightArrow: UIImageView = {
        let imageView = UIImageView(image: .rightArrow24)
        return imageView
    }()
}

extension MineTabHeaderCell: MineTabCellAction {
    func didSelectCell() {
        let profileEditVC = MyProfileEditViewController()
        self.navigationController()?.pushViewController(profileEditVC, animated: true)
    }
}
