//
//  ChatMemberNameView.swift
//  MOSS
//

import MossKit
import UIKit

/// Reusable component showing a member name plus a trailing badge.
/// When horizontal space is tight, the trailing badge is kept and the name label truncates.
final class ChatMemberNameView: UIView {
    enum Style {
        case normal
        case role(ChatMemberRoleBadgeView.Style)
        case anonymous
    }

    private var style: Style = .normal

    var text: String? {
        get { nameLabel.text }
        set {
            nameLabel.attributedText = nil
            nameLabel.text = newValue
            refreshLayout()
        }
    }

    var attributedText: NSAttributedString? {
        get { nameLabel.attributedText }
        set {
            nameLabel.text = nil
            nameLabel.attributedText = newValue
            refreshLayout()
        }
    }

    var font: UIFont {
        get { nameLabel.font }
        set {
            nameLabel.font = newValue
            refreshLayout()
        }
    }

    var textColor: UIColor {
        get { nameLabel.textColor }
        set {
            nameLabel.textColor = newValue
            refreshLayout()
        }
    }

    /// Configures the name and trailing badge in one call.
    /// On cell reuse the name, attributed text and badge are usually set together; batching them here avoids calling property setters back to back,
    /// which would trigger `invalidateIntrinsicContentSize()` / `setNeedsLayout()` several times within one update pass.
    func configure(
        text: String? = nil,
        attributedText: NSAttributedString? = nil,
        style: Style = .normal
    ) {
        if let attributedText {
            nameLabel.text = nil
            nameLabel.attributedText = attributedText
        } else {
            nameLabel.attributedText = nil
            nameLabel.text = text
        }
        self.style = style
        updateStyle()
        refreshLayout()
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupSubviews()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layoutContent(in: bounds.size)
    }

    override var intrinsicContentSize: CGSize {
        return sizeThatFits(CGSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude))
    }

    override func sizeThatFits(_ size: CGSize) -> CGSize {
        let badgeSize = currentBadgeSize()
        let nameSize = nameLabel.sizeThatFits(CGSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude))
        var width = ceil(nameSize.width)
        if badgeSize.width > 0.0 {
            width += (width > 0.0 ? Layout.nameBadgeSpacing : 0.0) + badgeSize.width
        }

        let height = max(nameSize.height, badgeSize.height)
        return CGSize(width: min(size.width, width), height: ceil(height))
    }

    private func setupSubviews() {
        clipsToBounds = true
        addSubview(nameLabel)
        addSubview(anonymousImageView)
        addSubview(badgeView)
    }

    private func layoutContent(in size: CGSize) {
        let badgeSize = currentBadgeSize()
        let hasBadge = badgeSize.width > 0.0
        let reservedSpacing = hasBadge ? Layout.nameBadgeSpacing : 0.0
        let maxNameWidth = max(0.0, size.width - badgeSize.width - reservedSpacing)
        let idealNameWidth = nameLabel.sizeThatFits(
            CGSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        ).width
        let nameWidth = min(ceil(idealNameWidth), maxNameWidth)
        let nameHeight = min(size.height, nameLabel.intrinsicContentSize.height)
        let nameY = (size.height - nameHeight) / 2.0

        nameLabel.frame = CGRect(
            x: 0.0,
            y: nameY,
            width: nameWidth,
            height: nameHeight
        )
        let spacing = hasBadge && nameWidth > 0.0 ? Layout.nameBadgeSpacing : 0.0
        let badgeFrame = CGRect(
            x: nameLabel.frame.maxX + spacing,
            y: (size.height - badgeSize.height) / 2.0,
            width: badgeSize.width,
            height: badgeSize.height
        )
        switch style {
        case .anonymous:
            anonymousImageView.frame = badgeFrame
            badgeView.frame = .zero
        case .role:
            badgeView.frame = badgeFrame
            anonymousImageView.frame = .zero
        case .normal:
            anonymousImageView.frame = .zero
            badgeView.frame = .zero
        }
    }

    private func currentBadgeSize() -> CGSize {
        switch style {
        case .anonymous:
            return Layout.anonymousImageSize
        case .role:
            return badgeView.sizeThatFits(CGSize(width: CGFloat.greatestFiniteMagnitude, height: Layout.badgeHeight))
        case .normal:
            return .zero
        }
    }

    private func updateStyle() {
        switch style {
        case .normal:
            anonymousImageView.image = nil
            anonymousImageView.isHidden = true
            badgeView.style = nil
        case .role(let badgeStyle):
            anonymousImageView.image = nil
            anonymousImageView.isHidden = true
            badgeView.style = badgeStyle
        case .anonymous:
            anonymousImageView.image = .channelMemberAnonymous
            anonymousImageView.isHidden = false
            badgeView.style = nil
        }
    }

    private func refreshLayout() {
        invalidateIntrinsicContentSize()
        setNeedsLayout()
    }

    private enum Layout {
        static let nameBadgeSpacing: CGFloat = 4.0
        static let badgeHeight: CGFloat = 18.0
        static let anonymousImageSize = CGSize(width: 20.0, height: 20.0)
    }

    private lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .bodyLarge)
        label.textColor = .textColorSecondary
        label.lineBreakMode = .byTruncatingTail
        label.numberOfLines = 1
        return label
    }()

    private lazy var anonymousImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.isHidden = true
        return imageView
    }()

    private lazy var badgeView = ChatMemberRoleBadgeView()
}
