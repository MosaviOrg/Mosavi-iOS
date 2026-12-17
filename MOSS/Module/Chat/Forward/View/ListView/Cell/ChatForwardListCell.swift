//
//  ChatForwardListCell.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import UIKit
import MossKit
import SDWebImage
import SnapKit

private extension ForwardChatModel.DisableReason {
    var titleIcon: UIImage {
        switch self {
        case .currentUserAnonymousInChannel:
            return .channelMemberAnonymous
        case .channelAllMuted:
            return .channelAllMuted
        }
    }
}

class ChatForwardListCell: BaseTableViewCell {

    deinit {
        removeMetadataObserver()
    }

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        normalColor = .bgColorContainer
        highlightedColor = .bgColorContainerActive
        addMetadataObserver()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        forwardModel = nil
    }

    // MARK: - Data

    var forwardModel: ForwardChatModel? {
        didSet {
            updateUI()
        }
    }

    func didSelectedCell() {
        forwardModel?.toggleState()
        updateUI()
    }

    func updateUI() {
        guard let model = forwardModel else {
            return
        }
        switch model.chatType {
        case .dm:
            avatarImageView.sd_setImage(with: model.avatarURL, placeholderImage: .defaultAvatar)
        case .channel:
            avatarImageView.sd_setImage(with: model.avatarURL, placeholderImage: .defaultChannelAvatar)
        case .group:
            avatarImageView.sd_setImage(with: model.avatarURL, placeholderImage: .defaultGroupAvatar)
        case .team:
            break
        }
        updateTitle(model: model)
        updateState(model: model)
        updateLabelView()
    }

    private func updateTitle(model: ForwardChatModel) {
        guard let disableIcon = model.disableReason?.titleIcon else {
            titleLabel.attributedText = nil
            titleLabel.text = model.displayName
            return
        }

        let attachment = NSTextAttachment()
        attachment.image = disableIcon
        attachment.bounds = CGRect(x: 0, y: -3.0, width: 20.0, height: 20.0)

        let text = NSMutableAttributedString(
            string: model.displayName,
            attributes: [
                .font: UIFont.pingFangSemibold(ofSize: .bodyLarge),
                .foregroundColor: UIColor.textColorSecondary
            ]
        )
        text.append(NSAttributedString(string: " "))
        text.append(NSAttributedString(attachment: attachment))
        titleLabel.attributedText = text
    }

    func updateState(model: ForwardChatModel) {
        guard model.isEnabled else {
            selectImageView.image = .groupMemberUnselect
            contentView.alpha = SettingsServiceInstance.isDarkInterfaceStyle ? 0.5 : 0.3
            return
        }
        switch model.state {
        case .unselect:
            selectImageView.image = .groupMemberUnselect
            contentView.alpha = 1.0
        case .select:
            selectImageView.image = .groupMemberSelect
            contentView.alpha = 1.0
        }
    }

    func updateUI(isSticky: Bool) {
        if isSticky {
            normalColor = .bgColorSecondarycontainer
            highlightedColor = .bgColorSecondarycontainerActive
        } else {
            normalColor = .bgColorContainer
            highlightedColor = .bgColorContainerActive
        }
    }

    func updateLabelView() {
        if let ttl = forwardModel?.barTTL, ttl > 0 {
            timeLabel.text = TimeUnitLocalized.localizedDurationString(ttl, precision: 0)
            labelView.addSubview(clockImageView)
            labelView.addSubview(timeLabel)
            labelView.snp.remakeConstraints { make in
                make.left.equalTo(avatarImageView.snp.right).offset(16)
                make.right.equalToSuperview().inset(16)
                make.centerY.equalTo(avatarImageView)
                make.top.equalTo(titleLabel)
                make.bottom.equalTo(clockImageView)
            }
            clockImageView.snp.makeConstraints { make in
                make.left.equalToSuperview()
                make.top.equalTo(titleLabel.snp.bottom).offset(4)
                make.width.height.equalTo(14)
            }
            timeLabel.snp.makeConstraints { make in
                make.left.equalTo(clockImageView.snp.right).offset(4)
                make.centerY.equalTo(clockImageView)
            }
        } else {
            clockImageView.removeFromSuperview()
            timeLabel.removeFromSuperview()
            labelView.snp.remakeConstraints { make in
                make.left.equalTo(avatarImageView.snp.right).offset(16)
                make.right.equalToSuperview().inset(16)
                make.centerY.equalTo(avatarImageView)
                make.top.bottom.equalTo(titleLabel)
            }
        }
    }

    // MARK: - Observer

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
        if let forwardModel, forwardModel.chatId == pubkey {
            let userEntity = UserMetadataOpr.shared.find(pubkey: pubkey)
            forwardModel.updateMetadata(with: userEntity)
            DispatchQueue.asyncMain {
                self.updateUI()
            }
        }
    }

    // MARK: - UI

    override func setupSubviews() {
        contentView.addSubview(selectImageView)
        contentView.addSubview(avatarImageView)
        contentView.addSubview(separatorLine)
        contentView.addSubview(labelView)
        labelView.addSubview(titleLabel)
    }

    override func buildConstraints() {
        selectImageView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(16)
            make.width.height.equalTo(20)
            make.centerY.equalToSuperview()
        }
        avatarImageView.snp.makeConstraints { make in
            make.left.equalTo(selectImageView.snp.right).offset(16)
            make.width.height.equalTo(38)
            make.centerY.equalToSuperview()
        }
        labelView.snp.makeConstraints { make in
            make.left.equalTo(avatarImageView.snp.right).offset(16)
            make.right.equalToSuperview().inset(16)
            make.centerY.equalTo(avatarImageView)
            make.top.bottom.equalTo(titleLabel)
        }
        titleLabel.snp.makeConstraints { make in
            make.left.top.right.equalToSuperview()
            make.height.equalTo(20)
        }
        separatorLine.snp.makeConstraints { make in
            make.left.equalTo(titleLabel)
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

    lazy var labelView: UIView = {
        return UIView()
    }()

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .bodyLarge)
        label.textColor = .textColorSecondary
        return label
    }()

    lazy var clockImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .clock
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    lazy var timeLabel: UILabel = {
        let label = UILabel()
        label.textColor = .textColorDisabled
        label.font = .pingFangRegular(ofSize: .bodySmall)
        label.textAlignment = .center
        return label
    }()
}
