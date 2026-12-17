//
//  ChannelApplyJoinOptionView.swift
//  MOSS
//

import UIKit
import SnapKit
import MossKit

final class ChannelApplyJoinOptionView: UIControl {
    static let minHeight: CGFloat = 110.0

    enum Style {
        case `public`
        case anonymous

        var title: String {
            switch self {
            case .public:
                return "channel_preview_page_join_option_public_title".localized
            case .anonymous:
                return "channel_preview_page_join_option_invisible_title".localized
            }
        }

        var desc: String {
            switch self {
            case .public:
                return "channel_preview_page_join_option_public_desc".localized
            case .anonymous:
                return "channel_preview_page_join_option_invisible_desc".localized
            }
        }

        var selectedIcon: UIImage {
            switch self {
            case .public:
                return .channelApplyPublicSelect
            case .anonymous:
                return .channelApplyAnonymousSelect
            }
        }

        var unselectedIcon: UIImage {
            switch self {
            case .public:
                return .channelApplyPublicUnselect
            case .anonymous:
                return .channelApplyAnonymousUnselect
            }
        }
    }

    init(style: Style) {
        self.style = style
        super.init(frame: .zero)

        titleLabel.text = style.title
        descLabel.text = style.desc

        setupSubviews()
        buildConstraints()
        updateSelected(false)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private let style: Style

    func updateSelected(_ isSelected: Bool) {
        if isSelected {
            backgroundColor = UIColor.brand4.withAlphaComponent(0.2)
            layer.borderWidth = 1.0
            layer.borderColor = UIColor.brand4.cgColor
            titleLabel.textColor = .brand7
            descLabel.textColor = .textColorSecondary
            iconImageView.image = style.selectedIcon
            indicatorImageView.image = .channelApplyMarkSelect
        } else {
            backgroundColor = .bgColorSecondarycontainer
            layer.borderWidth = 0
            layer.borderColor = UIColor.clear.cgColor
            titleLabel.textColor = .textColorSecondary
            descLabel.textColor = .textColorPlaceholder
            iconImageView.image = style.unselectedIcon
            indicatorImageView.image = .channelApplyMarkUnselect
        }
    }

    private func setupSubviews() {
        layer.cornerRadius = 6.0
        layer.masksToBounds = true

        addSubview(iconImageView)
        addSubview(titleLabel)
        addSubview(descLabel)
        addSubview(indicatorImageView)
    }

    private func buildConstraints() {
        iconImageView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(20.0)
            make.top.equalToSuperview().offset(20.0)
            make.width.height.equalTo(28.0)
        }

        titleLabel.snp.makeConstraints { make in
            make.left.equalTo(iconImageView.snp.right).offset(10.0)
            make.right.equalToSuperview().inset(20.0)
            make.centerY.equalTo(iconImageView.snp.centerY)
        }

        descLabel.snp.makeConstraints { make in
            make.left.equalTo(titleLabel)
            make.right.equalTo(indicatorImageView.snp.left).offset(-10.0)
            make.top.equalTo(titleLabel.snp.bottom).offset(10.0)
            make.bottom.lessThanOrEqualToSuperview().inset(20.0)
        }

        indicatorImageView.snp.makeConstraints { make in
            make.width.height.equalTo(20.0)
            make.right.equalToSuperview().inset(10.0)
            make.bottom.equalToSuperview().inset(10.0)
        }
    }

    private lazy var iconImageView: UIImageView = {
        let imageView = UIImageView(image: style.unselectedIcon)
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.numberOfLines = 1
        label.setContentHuggingPriority(.required, for: .vertical)
        label.setContentCompressionResistancePriority(.required, for: .vertical)
        return label
    }()

    private lazy var descLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodySmall)
        label.numberOfLines = 0
        label.setContentHuggingPriority(.required, for: .vertical)
        label.setContentCompressionResistancePriority(.required, for: .vertical)
        return label
    }()

    private lazy var indicatorImageView: UIImageView = {
        let imageView = UIImageView(image: .channelApplyMarkUnselect)
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
}
