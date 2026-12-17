//
//  ChatTabChatCell.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit
import SDWebImage

class ChatTabChatCell: BaseTableViewCell {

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
        NotificationCenter.default.removeObserver(self)
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        avatarRenderKey = nil
        descView.prepareForReuse()
//        chatModel?.delegate = nil
    }

    // MARK: - Update

    private(set) var chatModel: ChatModel?
    /// Business key of the avatar already rendered in this cell, to avoid overwriting the placeholder repeatedly when the same conversation refreshes.
    var avatarRenderKey: String?

    public func updateModel(model: ChatModel?) {
        chatModel = model
        chatModel?.delegate = self
        updateUI()
    }

    // MARK: - UI

    override func setupSubviews() {
        contentView.addSubview(avatarImageView)
        contentView.addSubview(nameView)
        contentView.addSubview(descView)
        contentView.addSubview(timeLabel)
        contentView.addSubview(muteImageView)
        contentView.addSubview(callImageView)
        contentView.addSubview(badgeView)
        badgeView.addSubview(badgeLabel)
        contentView.addSubview(separatorLine)
    }

    override func buildConstraints() {
        avatarImageView.snp.makeConstraints { make in
            make.width.height.equalTo(ChatTabBaseUI.Chat.avatarWH)
            make.left.equalToSuperview().offset(ChatTabBaseUI.Chat.lrPadding)
            make.top.equalToSuperview().offset(ChatTabBaseUI.Chat.avatarTopOffset)
        }
        nameView.snp.makeConstraints { make in
            make.height.equalTo(ChatTabBaseUI.Chat.nameHeight)
            make.top.equalTo(avatarImageView).offset(1)
            make.left.equalTo(avatarImageView.snp.right).offset(ChatTabBaseUI.Chat.textLeftOffset)
            make.right.equalTo(timeLabel.snp.left).offset(-8)
        }
        descView.snp.makeConstraints { make in
            make.height.equalTo(ChatTabBaseUI.Chat.descHeight)
            make.bottom.equalTo(avatarImageView).offset(-1)
            make.left.right.equalTo(nameView)
        }
        timeLabel.snp.makeConstraints { make in
            make.top.equalTo(nameView)
            make.right.equalToSuperview().inset(ChatTabBaseUI.Chat.lrPadding)
        }
        muteImageView.snp.makeConstraints { make in
            make.width.height.equalTo(ChatTabBaseUI.Chat.iconWH)
            make.right.equalTo(timeLabel)
            make.centerY.equalTo(descView)
        }
        callImageView.snp.makeConstraints { make in
            make.width.height.equalTo(ChatTabBaseUI.Chat.iconWH)
            make.right.equalTo(timeLabel)
            make.centerY.equalTo(descView)
        }
        separatorLine.snp.makeConstraints { make in
            make.left.equalTo(nameView)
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

    lazy var nameView: ChatNameIconView = {
        let view = ChatNameIconView()
        view.font = .pingFangSemibold(ofSize: .titleMedium)
        view.textColor = .textColorSecondary
        return view
    }()

    lazy var descView: ChatCellDescView = {
        return ChatCellDescView()
    }()

    lazy var timeLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodySmall)
        label.textColor = .textColorDisabled
        label.textAlignment = .right
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        return label
    }()

    lazy var muteImageView: UIImageView = {
        let imageView = UIImageView(image: .chatMute16)
        imageView.isHidden = true
        return imageView
    }()

    lazy var callImageView: UIImageView = {
        let imageView = UIImageView(image: .chatCellCallingGray)
        imageView.isHidden = true
        return imageView
    }()

    lazy var badgeView: UIView = {
        let view = UIView()
        view.backgroundColor = .error6
        view.isHidden = true
        return view
    }()

    lazy var badgeLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyExtraSmall)
        label.textColor = .white100
        return label
    }()
}
