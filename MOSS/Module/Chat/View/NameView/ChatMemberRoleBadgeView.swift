//
//  ChatMemberRoleBadgeView.swift
//  MOSS
//

import MossClientDB
import MossKit
import UIKit

final class ChatMemberRoleBadgeView: UIView {
    enum Style: Equatable {
        case channelOwner
        case channelAdmin
        case groupOwner
        case groupAdmin

        init?(channelRole: ChannelMemberRole) {
            switch channelRole {
            case .owner:
                self = .channelOwner
            case .admin:
                self = .channelAdmin
            case .member:
                return nil
            }
        }

        init?(groupRole: GroupMemberRole) {
            switch groupRole {
            case .owner:
                self = .groupOwner
            case .admin:
                self = .groupAdmin
            case .member:
                return nil
            }
        }

        var title: String {
            switch self {
            case .channelOwner:
                return "channel_member_role_badge_owner".localized
            case .channelAdmin:
                return "channel_member_role_badge_admin".localized
            case .groupOwner:
                return "group_member_role_badge_owner".localized
            case .groupAdmin:
                return "group_member_role_badge_admin".localized
            }
        }

        var image: UIImage? {
            switch self {
            case .channelOwner, .groupOwner:
                return .channelOwnerTag
            case .channelAdmin, .groupAdmin:
                return .channelAdminTag
            }
        }

        var backgroundColor: UIColor {
            switch self {
            case .channelOwner, .groupOwner:
                return UIColor.color(hexString: "#FFC700")
            case .channelAdmin, .groupAdmin:
                return UIColor.color(hexString: "#7B61FF")
            }
        }
    }

    var style: Style? {
        didSet {
            updateUI()
        }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupSubviews()
        updateUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        layer.cornerRadius = Layout.cornerRadius

        let hasIcon = iconImageView.image != nil
        let iconX = Layout.horizontalPadding
        let iconY = (bounds.height - Layout.iconSize) / 2.0
        iconImageView.frame = CGRect(
            x: iconX,
            y: iconY,
            width: Layout.iconSize,
            height: Layout.iconSize
        )

        let titleX = hasIcon ? iconImageView.frame.maxX + Layout.iconTitleSpacing : Layout.horizontalPadding
        let titleWidth = max(0.0, bounds.width - titleX - Layout.horizontalPadding)
        titleLabel.frame = CGRect(
            x: titleX,
            y: 0.0,
            width: titleWidth,
            height: bounds.height
        )
    }

    override var intrinsicContentSize: CGSize {
        return sizeThatFits(CGSize(width: CGFloat.greatestFiniteMagnitude, height: Layout.height))
    }

    override func sizeThatFits(_ size: CGSize) -> CGSize {
        guard style != nil else {
            return .zero
        }

        let titleWidth = titleLabel.intrinsicContentSize.width
        let iconWidth = iconImageView.image == nil ? 0.0 : Layout.iconSize + Layout.iconTitleSpacing
        let width = Layout.horizontalPadding * 2.0 + iconWidth + titleWidth
        return CGSize(width: ceil(width), height: Layout.height)
    }

    private func setupSubviews() {
        addSubview(iconImageView)
        addSubview(titleLabel)
    }

    private func updateUI() {
        guard let style else {
            isHidden = true
            iconImageView.image = nil
            titleLabel.text = nil
            invalidateIntrinsicContentSize()
            setNeedsLayout()
            return
        }

        isHidden = false
        backgroundColor = style.backgroundColor
        iconImageView.image = style.image
        iconImageView.isHidden = style.image == nil
        titleLabel.text = style.title
        invalidateIntrinsicContentSize()
        setNeedsLayout()
    }

    private enum Layout {
        static let height: CGFloat = 18.0
        static let iconSize: CGFloat = 12.0
        static let horizontalPadding: CGFloat = 8.0
        static let iconTitleSpacing: CGFloat = 4.0
        static let cornerRadius: CGFloat = 4.0
    }

    private lazy var iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: 10.0)
        label.textColor = .white
        label.lineBreakMode = .byTruncatingTail
        return label
    }()
}
