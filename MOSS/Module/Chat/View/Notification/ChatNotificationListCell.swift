//
//  ChatNotificationListCell.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossKit
import SnapKit
import SDWebImage

final class ChatNotificationListCell: BaseTableViewCell {

    static let cellHeight: CGFloat = 72.0

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        normalColor = .bgColorContainer
        highlightedColor = .bgColorContainerActive
        selectionStyle = .none
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        avatarImageView.image = nil
        titleLabel.text = nil
        detailLabel.text = nil
        timeLabel.text = nil
        statusLabel.text = nil
    }

    var cellModel: ChatNotificationCellModel? {
        didSet {
            updateUI()
        }
    }

    private func updateUI() {
        guard let cellModel else {
            return
        }
        avatarImageView.sd_setImage(with: cellModel.chatAvatarURL, placeholderImage: cellModel.avatarPlaceholder)
        titleLabel.text = cellModel.titleText
        detailLabel.text = cellModel.detailText
        timeLabel.text = cellModel.timeText
        statusLabel.text = cellModel.statusText
        statusLabel.textColor = cellModel.statusColor
    }

    override func setupSubviews() {
        contentView.addSubview(avatarImageView)
        contentView.addSubview(infoStackView)
        infoStackView.addArrangedSubview(titleLabel)
        infoStackView.addArrangedSubview(detailLabel)
        infoStackView.addArrangedSubview(timeLabel)
        contentView.addSubview(statusLabel)
        contentView.addSubview(separatorLine)
    }

    override func buildConstraints() {
        avatarImageView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(16)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(38)
        }
        statusLabel.snp.makeConstraints { make in
            make.right.equalToSuperview().offset(-16)
            make.centerY.equalToSuperview()
        }
        infoStackView.snp.makeConstraints { make in
            make.left.equalTo(avatarImageView.snp.right).offset(16)
            make.right.equalTo(statusLabel.snp.left).offset(-8)
            make.centerY.equalToSuperview()
        }
        separatorLine.snp.makeConstraints { make in
            make.left.equalTo(titleLabel)
            make.right.bottom.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    private lazy var avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.layer.cornerRadius = 3.2
        imageView.layer.masksToBounds = true
        return imageView
    }()

    private lazy var infoStackView: UIStackView = {
        let sv = UIStackView()
        sv.axis = .vertical
        sv.spacing = 4
        sv.alignment = .fill
        return sv
    }()

    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorSecondary
        label.numberOfLines = 1
        label.lineBreakMode = .byTruncatingTail
        label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        label.setContentHuggingPriority(.defaultLow, for: .horizontal)
        return label
    }()

    private lazy var detailLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodySmall)
        label.textColor = .textColorPlaceholder
        label.numberOfLines = 2
        label.lineBreakMode = .byTruncatingTail
        label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        label.setContentHuggingPriority(.defaultLow, for: .horizontal)
        return label
    }()

    private lazy var timeLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodySmall)
        label.textColor = .textColorPlaceholder
        label.numberOfLines = 1
        return label
    }()

    private lazy var statusLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodySmall)
        label.textAlignment = .right
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        label.setContentHuggingPriority(.required, for: .horizontal)
        return label
    }()
}
