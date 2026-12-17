//
//  ContactProfileDescCell.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit
import SnapKit

class ContactProfileDescCell: BaseTableViewCell {

    var cellType: ContactProfileCellType? = .desc

    // MARK: UI
    override func setupSubviews() {
        contentView.backgroundColor = .bgColorContainer
        contentView.addSubview(titleLabel)
        contentView.addSubview(descLabel)
        contentView.addSubview(arrowIcon)
    }

    override func buildConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(ContactProfileBaseUI.contentLROffset)
            make.centerY.equalToSuperview()
            make.width.equalTo(ContactProfileBaseUI.leftContentWidth)
        }
        arrowIcon.snp.makeConstraints { make in
            make.right.equalToSuperview().inset(ContactProfileBaseUI.contentLROffset)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(ContactProfileBaseUI.arrowIconWH)
        }
        descLabel.snp.makeConstraints { make in
            make.left.equalTo(titleLabel.snp.right).offset(ContactProfileBaseUI.leftContentPaddingR)
            make.right.equalTo(arrowIcon.snp.left).offset(-ContactProfileBaseUI.arrowPaddingL)
            make.verticalEdges.equalToSuperview().inset(ContactProfileBaseUI.descTBOffset)
        }
    }

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorSecondary
        label.text = "description_title".localized
        label.adjustsFontSizeToFitWidth = true
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        return label
    }()

    lazy var descLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .titleMedium)
        label.textColor = .textColorPlaceholder
        label.textAlignment = .left
        label.numberOfLines = 3
        return label
    }()

    lazy var arrowIcon: UIImageView = {
        return UIImageView(image: .rightArrow24)
    }()
}

extension ContactProfileDescCell: ContactProfileCellProtocol {

    func updateUI(with userEntity: UserMetadataEntity) {
        var text = " "
        if let about = userEntity.about {
            text = about
        }
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.minimumLineHeight = ContactProfileBaseUI.descTextLineHeight
        paragraphStyle.lineBreakMode = .byTruncatingTail
        let attributedString = NSAttributedString(string: text, attributes: [
            .paragraphStyle: paragraphStyle,
            .font: descLabel.font as Any
        ])
        descLabel.attributedText = attributedString
        descLabel.sizeToFit()
    }
}
