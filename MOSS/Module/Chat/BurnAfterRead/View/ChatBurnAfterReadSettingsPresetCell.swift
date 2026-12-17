//
//  ChatBurnAfterReadSettingsPresetCell.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit
import SnapKit

class ChatBurnAfterReadSettingsPresetCell: BaseTableViewCell {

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
        guard let cellType = cellType else { return }
        titleLabel.text = cellType.title
        let matchedType = ChatBurnAfterReadSettingsCellType(ttlContent)
        if matchedType == cellType {
            checkImageView.isHidden = false
        } else {
            checkImageView.isHidden = true
        }
    }

    // MARK: UI
    override func setupSubviews() {
        contentView.addSubview(titleLabel)
        contentView.addSubview(checkImageView)
        contentView.addSubview(separatorLine)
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
        separatorLine.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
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
}
