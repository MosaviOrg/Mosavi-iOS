//
//  ChatBurnAfterReadSettingsCustomCell.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit
import SnapKit

class ChatBurnAfterReadSettingsCustomCell: BaseTableViewCell {
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorContainer
        normalColor = .bgColorContainer
        highlightedColor = .bgColorContainerActive
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var cellType: ChatBurnAfterReadSettingsCellType?

    func configure(ttlContent: BurnAfterReadTTLContent?) {
        guard let cellType else { return }
        let matchedType = ChatBurnAfterReadSettingsCellType(ttlContent)

        titleLabel.text = cellType.title

        if matchedType == cellType, let ttl = ttlContent?.ttl, ttl > 0 {
            let timeUnitLocalized = TimeUnitLocalized.localizedDurationString(ttl, precision: 0)
            descLabel.text = timeUnitLocalized
        } else {
            descLabel.text = nil
        }

        if matchedType == cellType {
            checkImageView.isHidden = false
        } else {
            checkImageView.isHidden = true
        }
    }

    override func setupSubviews() {
        contentView.addSubview(titleLabel)
        contentView.addSubview(checkImageView)
        contentView.addSubview(arrowImageView)
        contentView.addSubview(separatorLine)
        contentView.addSubview(descLabel)
    }

    override func buildConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(56)
            make.centerY.equalToSuperview()
        }
        checkImageView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(16)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(24)
        }
        arrowImageView.snp.makeConstraints { make in
            make.right.equalToSuperview().offset(-16)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(24)
        }
        separatorLine.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
        descLabel.snp.makeConstraints { make in
            make.right.equalTo(arrowImageView.snp.left)
            make.centerY.equalToSuperview()
        }
    }

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleSmall)
        label.textColor = .textColorPrimary
        return label
    }()

    lazy var checkImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .check24
        imageView.contentMode = .scaleAspectFit
        imageView.isHidden = true
        return imageView
    }()

    lazy var descLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textColor = .textColorPlaceholder
        return label
    }()

    lazy var arrowImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .rightArrowGray24
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
}
