//
//  GroupChatListGroupCell.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossClientDB
import MossKit
import SnapKit
import SDWebImage

class GroupChatListGroupCell: BaseTableViewCell {

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        normalColor = .bgColorContainer
        highlightedColor = .bgColorContainerActive
        selectionStyle = .none
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var groupEntity: GroupMetadataEntity? {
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

    func updateUI() {
        avatarImageView.sd_setImage(with: groupEntity?.avatarURL, placeholderImage: .defaultGroupAvatar)
        nameLabel.text = groupEntity?.groupName
        if let count = groupEntity?.memberCount, count > 0 {
            countLabel.text = "(\(count))"
        } else {
            countLabel.text = nil
        }

        let nameLeftOffset = GroupChatListBaseUI.avatarWH + GroupChatListBaseUI.lrPadding * 2.0
        let countRightOffset = GroupChatListBaseUI.lrPadding * 2.0
        let nameWidth = nameLabel.intrinsicContentSize.width
        let countWidth = countLabel.intrinsicContentSize.width
        if nameWidth + countWidth > (contentView.width - nameLeftOffset - countRightOffset) {
            // name+count label width is beyond cell width
            nameLabel.snp.remakeConstraints { make in
                make.left.equalTo(avatarImageView.snp.right).offset(GroupChatListBaseUI.lrPadding)
                make.right.equalTo(countLabel.snp.left)
                make.centerY.equalToSuperview()
            }
            countLabel.snp.remakeConstraints { make in
                make.left.equalTo(nameLabel.snp.right)
                make.right.equalToSuperview().inset(countRightOffset)
                make.width.equalTo(countWidth)
                make.centerY.equalToSuperview()
            }
        } else {
            nameLabel.snp.remakeConstraints { make in
                make.left.equalTo(avatarImageView.snp.right).offset(GroupChatListBaseUI.lrPadding)
                make.width.equalTo(nameWidth)
                make.centerY.equalToSuperview()
            }
            countLabel.snp.remakeConstraints { make in
                make.left.equalTo(nameLabel.snp.right)
                make.right.equalToSuperview().inset(countRightOffset)
                make.centerY.equalToSuperview()
            }
        }
    }

    // MARK: - UI

    override func setupSubviews() {
        contentView.addSubview(avatarImageView)
        contentView.addSubview(nameLabel)
        contentView.addSubview(countLabel)
        contentView.addSubview(separatorLine)
    }

    override func buildConstraints() {
        avatarImageView.snp.makeConstraints { make in
            make.width.height.equalTo(GroupChatListBaseUI.avatarWH)
            make.centerY.equalToSuperview()
            make.left.equalToSuperview().offset(GroupChatListBaseUI.lrPadding)
        }
        nameLabel.snp.makeConstraints { make in
            make.left.equalTo(avatarImageView.snp.right).offset(GroupChatListBaseUI.lrPadding)
            make.centerY.equalToSuperview()
        }
        countLabel.snp.makeConstraints { make in
            make.left.equalTo(nameLabel.snp.right)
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

    lazy var countLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorPlaceholder
        return label
    }()
}
