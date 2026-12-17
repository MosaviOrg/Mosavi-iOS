//
//  ChatForwardSendChatCell.swift
//  MOSS
//

import MossClientUI
import SnapKit
import MossKit
import SDWebImage

class ChatForwardSendChatCell: BaseTableViewCell, ChatForwardSendCellProtocol {

    static let chatHeight: CGFloat = 56
    static let bottomPadding: CGFloat = 4
    static let lrPadding: CGFloat = 20
    static let cellHeight: CGFloat = chatHeight + bottomPadding

    static let avatarSize: CGFloat = 38
    static let iconSize: CGFloat = 24

    func bind(chatModel: ForwardChatModel?) {
        guard let chatModel else { return }
        titleLabel.text = chatModel.displayName
        switch chatModel.chatType {
        case .dm:
            avatarImageView.sd_setImage(with: chatModel.avatarURL, placeholderImage: .defaultAvatar)
        case .channel:
            avatarImageView.sd_setImage(with: chatModel.avatarURL, placeholderImage: .defaultChannelAvatar)
        case .group:
            avatarImageView.sd_setImage(with: chatModel.avatarURL, placeholderImage: .defaultGroupAvatar)
        case .team:
            break
        }
        updateLabelView(forwardModel: chatModel)
    }

    func showSeparatorLine(_ show: Bool) {
        separatorLine.isHidden = !show
    }

    func updateLabelView(forwardModel: ForwardChatModel) {
        if let ttl = forwardModel.barTTL, ttl > 0 {
            timeLabel.text = TimeUnitLocalized.localizedDurationString(ttl, precision: 0)
            labelView.addSubview(clockImageView)
            labelView.addSubview(timeLabel)
            labelView.snp.remakeConstraints { make in
                make.left.equalTo(avatarImageView.snp.right).offset(8)
                make.right.equalTo(rightIcon.snp.left).offset(-8)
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
                make.left.equalTo(avatarImageView.snp.right).offset(8)
                make.right.equalTo(rightIcon.snp.left).offset(-8)
                make.centerY.equalTo(avatarImageView)
                make.top.bottom.equalTo(titleLabel)
            }
        }
    }

    // MARK: - layout

    override func setupSubviews() {
        contentView.addSubview(containerView)
        containerView.addSubview(avatarImageView)
        containerView.addSubview(rightIcon)
        containerView.addSubview(separatorLine)
        containerView.addSubview(labelView)
        labelView.addSubview(titleLabel)
    }

    override func buildConstraints() {
        containerView.snp.makeConstraints {
            $0.left.top.right.equalToSuperview()
            $0.height.equalTo(Self.chatHeight)
        }
        avatarImageView.snp.makeConstraints {
            $0.left.equalToSuperview().offset(Self.lrPadding)
            $0.centerY.equalToSuperview()
            $0.width.height.equalTo(Self.avatarSize)
        }
        rightIcon.snp.makeConstraints {
            $0.right.equalToSuperview().offset(-Self.lrPadding)
            $0.centerY.equalToSuperview()
            $0.width.height.equalTo(Self.iconSize)
        }
        separatorLine.snp.makeConstraints {
            $0.left.equalTo(avatarImageView)
            $0.right.equalTo(rightIcon)
            $0.bottom.equalToSuperview()
            $0.height.equalTo(UIDevice.onePixel)
        }
        labelView.snp.makeConstraints {
            $0.left.equalTo(avatarImageView.snp.right).offset(8)
            $0.right.equalTo(rightIcon.snp.left).offset(-8)
            $0.centerY.equalTo(avatarImageView)
            $0.top.bottom.equalTo(titleLabel)
        }
        titleLabel.snp.makeConstraints {
            $0.left.top.right.equalToSuperview()
            $0.height.equalTo(20)
        }
    }

    // MARK: - view

    lazy var containerView: UIView = {
        return UIView()
    }()

    lazy var avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.layer.cornerRadius = 4.0
        imageView.layer.masksToBounds = true
        return imageView
    }()

    lazy var rightIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .circleRightArrow
        imageView.isHidden = true
        return imageView
    }()

    lazy var labelView: UIView = {
        return UIView()
    }()

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorPrimary
        label.numberOfLines = 1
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
