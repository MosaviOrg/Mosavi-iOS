//
//  ChannelChatListChannelCell.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossClientDB
import MossKit
import SnapKit
import UIKit

class ChannelChatListChannelCell: BaseTableViewCell {
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        normalColor = .bgColorContainer
        highlightedColor = .bgColorContainerActive
        selectionStyle = .none
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var channelEntity: ChannelMetadataEntity? {
        didSet {
            updateUI()
        }
    }

    var isLastCell: Bool = false {
        didSet {
            updateSeparatorLayout()
        }
    }

    var nameLeftOffset: CGFloat {
        return ChannelChatListBaseUI.avatarWH + ChannelChatListBaseUI.lrPadding * 2.0
    }

    var nameSuffixIcon: UIImage? {
        return nil
    }

    func updateUI() {
        avatarView.setImage(with: channelEntity?.avatarURL, scene: .channel)
        updateNameLabel()

        if let count = channelEntity?.memberCount, count > 0 {
            countLabel.text = "(\(count))"
        } else {
            countLabel.text = nil
        }

        let countRightOffset = ChannelChatListBaseUI.lrPadding * 2.0
        let nameWidth = nameLabel.intrinsicContentSize.width
        let countWidth = countLabel.intrinsicContentSize.width
        let availableWidth = contentView.width - nameLeftOffset - countRightOffset

        if nameWidth + countWidth > availableWidth {
            nameLabel.snp.remakeConstraints { make in
                make.left.equalTo(avatarView.snp.right).offset(ChannelChatListBaseUI.lrPadding)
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
                make.left.equalTo(avatarView.snp.right).offset(ChannelChatListBaseUI.lrPadding)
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

    override func setupSubviews() {
        contentView.addSubview(avatarView)
        contentView.addSubview(nameLabel)
        contentView.addSubview(countLabel)
        contentView.addSubview(separatorLine)
    }

    override func buildConstraints() {
        avatarView.snp.makeConstraints { make in
            make.width.height.equalTo(ChannelChatListBaseUI.avatarWH)
            make.centerY.equalToSuperview()
            make.left.equalToSuperview().offset(ChannelChatListBaseUI.lrPadding)
        }
        nameLabel.snp.makeConstraints { make in
            make.left.equalTo(avatarView.snp.right).offset(ChannelChatListBaseUI.lrPadding)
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

    lazy var avatarView: AvatarView = {
        let view = AvatarView()
        view.layer.cornerRadius = 4.0
        view.layer.masksToBounds = true
        return view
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

    // MARK: - Private

    private func updateNameLabel() {
        guard let suffixIcon = nameSuffixIcon, let name = channelEntity?.channelName else {
            nameLabel.attributedText = nil
            nameLabel.text = channelEntity?.channelName
            return
        }

        let attachment = NSTextAttachment()
        attachment.image = suffixIcon
        attachment.bounds = CGRect(x: 0, y: -3.0, width: 20.0, height: 20.0)

        let text = NSMutableAttributedString(
            string: name,
            attributes: [
                .font: UIFont.pingFangSemibold(ofSize: .titleMedium),
                .foregroundColor: UIColor.textColorSecondary
            ]
        )
        text.append(NSAttributedString(string: " "))
        text.append(NSAttributedString(attachment: attachment))
        nameLabel.attributedText = text
    }

    private func updateSeparatorLayout() {
        separatorLine.snp.remakeConstraints { make in
            make.left.equalTo(isLastCell ? avatarView : nameLabel)
            make.bottom.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }
}
