//
//  ChatNameIconView.swift
//  MOSS
//

import UIKit
import MossKit

/// Reusable component showing a name plus a trailing icon.
///
/// Uses frame layout internally and provides intrinsicContentSize, so it works with both Auto Layout and manual frames.
/// When horizontal space is tight, the trailing icon is kept and the name label truncates.
final class ChatNameIconView: UIView {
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

    var icon: UIImage? {
        get { iconImageView.image }
        set {
            iconImageView.image = newValue
            iconImageView.isHidden = newValue == nil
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
        }
    }

    func configure(
        text: String? = nil,
        attributedText: NSAttributedString? = nil,
        icon: UIImage? = nil
    ) {
        if let attributedText {
            nameLabel.text = nil
            nameLabel.attributedText = attributedText
        } else {
            nameLabel.attributedText = nil
            nameLabel.text = text
        }
        iconImageView.image = icon
        iconImageView.isHidden = icon == nil
        refreshLayout()
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        clipsToBounds = true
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
        return sizeThatFits(
            CGSize(
                width: CGFloat.greatestFiniteMagnitude,
                height: CGFloat.greatestFiniteMagnitude
            )
        )
    }

    override func sizeThatFits(_ size: CGSize) -> CGSize {
        let iconSize = currentIconSize()
        let nameSize = nameLabel.sizeThatFits(
            CGSize(
                width: CGFloat.greatestFiniteMagnitude,
                height: CGFloat.greatestFiniteMagnitude
            )
        )
        let spacing = iconSize.width > 0.0 && nameSize.width > 0.0 ? Layout.nameIconSpacing : 0.0
        let width = min(size.width, ceil(nameSize.width + spacing + iconSize.width))
        let height = max(nameSize.height, iconSize.height)
        return CGSize(width: width, height: ceil(height))
    }

    private func setupSubviews() {
        addSubview(nameLabel)
        addSubview(iconImageView)
    }

    private func layoutContent(in size: CGSize) {
        let iconSize = currentIconSize()
        let hasIcon = iconSize.width > 0.0
        let reservedSpacing = hasIcon ? Layout.nameIconSpacing : 0.0
        let maxNameWidth = max(0.0, size.width - iconSize.width - reservedSpacing)
        let idealNameWidth = nameLabel.sizeThatFits(
            CGSize(
                width: CGFloat.greatestFiniteMagnitude,
                height: CGFloat.greatestFiniteMagnitude
            )
        ).width
        let nameWidth = min(ceil(idealNameWidth), maxNameWidth)
        let spacing = hasIcon && nameWidth > 0.0 ? Layout.nameIconSpacing : 0.0
        let nameHeight = min(size.height, nameLabel.intrinsicContentSize.height)
        let nameY = (size.height - nameHeight) / 2.0
        let iconY = (size.height - iconSize.height) / 2.0

        nameLabel.frame = CGRect(
            x: 0.0,
            y: nameY,
            width: nameWidth,
            height: nameHeight
        )
        iconImageView.frame = CGRect(
            x: nameLabel.frame.maxX + spacing,
            y: iconY,
            width: iconSize.width,
            height: iconSize.height
        )
    }

    private func currentIconSize() -> CGSize {
        guard iconImageView.image != nil else {
            return .zero
        }
        return Layout.iconSize
    }

    private func refreshLayout() {
        invalidateIntrinsicContentSize()
        setNeedsLayout()
    }

    private enum Layout {
        static let nameIconSpacing: CGFloat = 0.0
        static let iconSize = CGSize(width: 20.0, height: 20.0)
    }

    private lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorSecondary
        label.lineBreakMode = .byTruncatingTail
        label.numberOfLines = 1
        return label
    }()

    private lazy var iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.isHidden = true
        return imageView
    }()
}
