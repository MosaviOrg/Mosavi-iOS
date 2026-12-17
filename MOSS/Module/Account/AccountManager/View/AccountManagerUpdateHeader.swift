//
//  AccountManagerUpdateHeader.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class AccountManagerUpdateHeader: BaseTableViewCell {
    static let titleText = "multi_account_force_update_complete_title".localized
    static let descText = "multi_account_force_update_complete_tip".localized
    static var descAttrText: NSAttributedString {
        let lines = descText
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        let result = NSMutableAttributedString()

        lines.enumerated().forEach { index, line in
            let paragraph = NSMutableParagraphStyle()
            paragraph.paragraphSpacing = index == lines.count - 1 ? 0 : 8
            paragraph.firstLineHeadIndent = 0
            paragraph.headIndent = 36
            paragraph.tailIndent = -20

            let tab = NSTextTab(textAlignment: .left, location: 12)
            paragraph.tabStops = [tab]
            paragraph.defaultTabInterval = 12

            let text = "\t\t•\t\(line)\n"
            let attr = NSAttributedString(
                string: text,
                attributes: [
                    .font: UIFont.pingFangRegular(ofSize: .bodySmall),
                    .foregroundColor: UIColor.textColorPlaceholder,
                    .paragraphStyle: paragraph
                ]
            )
            result.append(attr)
        }

        if result.string.hasSuffix("\n") {
            result.deleteCharacters(in: NSRange(location: result.length - 1, length: 1))
        }
        return result
    }

    static func cellHeight(viewWidth width: CGFloat) -> CGFloat {
        var height = 0.0
        height += AccountManagerBaseUI.Header.imageSize
        height += AccountManagerBaseUI.Header.titleMarginTop

        let text = titleText
        let font = AccountManagerBaseUI.Header.titleFont
        let textHeight = text.height(ofFont: font, maxWidth: width)

        height += textHeight
        height += AccountManagerBaseUI.Header.titleMarginTop

        let boundingRect = descAttrText.boundingRect(
            with: .init(width: width, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            context: nil
        )
        height += boundingRect.height
        height += AccountManagerBaseUI.Header.titleMarginBottom
        height += 1.0

        return ceil(height)
    }

    override func setupSubviews() {
        contentView.addSubview(logoView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(borderView)
        contentView.addSubview(descLabel)
    }

    override func buildConstraints() {
        logoView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.centerX.equalToSuperview()
            make.width.height.equalTo(AccountManagerBaseUI.Header.imageSize)
        }
        titleLabel.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(logoView.snp.bottom).offset(AccountManagerBaseUI.Header.titleMarginTop)
        }
        descLabel.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(titleLabel.snp.bottom).offset(AccountManagerBaseUI.Header.titleMarginTop)
            make.bottom.equalTo(borderView.snp.top).offset(-AccountManagerBaseUI.Header.titleMarginTop)
        }
        borderView.snp.makeConstraints { make in
            make.width.equalTo(AccountManagerBaseUI.Header.borderViewWidth)
            make.height.equalTo(1)
            make.centerX.equalToSuperview()
            make.bottom.equalToSuperview().offset(-AccountManagerBaseUI.Header.titleMarginTop)
        }
    }

    lazy var logoView: UIImageView = {
        let logoView = UIImageView(image: .upgradeLogo)
        logoView.contentMode = .scaleAspectFit
        return logoView
    }()

    lazy var titleLabel: UILabel = {
        let titleLabel = UILabel()
        titleLabel.text = Self.titleText
        titleLabel.font = AccountManagerBaseUI.Header.titleFont
        titleLabel.textColor = .textColorPrimary
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        return titleLabel
    }()

    lazy var borderView: UIView = {
        let borderView = UIView()
        borderView.backgroundColor = .componentStroke
        return borderView
    }()

    lazy var descLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 0
        label.attributedText = Self.descAttrText
        return label
    }()
}
