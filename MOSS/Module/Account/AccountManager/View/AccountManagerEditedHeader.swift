//
//  AccountManagerEditedHeader.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

/// Header view of the account management page in edit mode
class AccountManagerEditedHeader: BaseTableViewCell {
    private static let titleText = "multi_account_edit_accounts".localized
    private static let descText = "multi_account_edit_accounts_desc".localized

    static func cellHeight(viewWidth width: CGFloat) -> CGFloat {
        var height = 0.0
        height += AccountManagerBaseUI.Header.imageSize
        height += AccountManagerBaseUI.Header.titleMarginTop
        let text = titleText
        let font = AccountManagerBaseUI.Header.titleFont
        let textHeight = text.height(ofFont: font, maxWidth: width)

        height += textHeight
        height += AccountManagerBaseUI.Header.titleMarginTop

        let desctext = descText
        let descfont = AccountManagerBaseUI.Header.editDescFont
        let descHeight = desctext.height(ofFont: descfont, maxWidth: width)

        height += descHeight
        height += AccountManagerBaseUI.Header.titleMarginBottom

        return ceil(height)
    }

    override func setupSubviews() {
        contentView.addSubview(logoView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(descLabel)
        contentView.addSubview(borderView)
    }

    override func buildConstraints() {
        logoView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.centerX.equalToSuperview()
            make.width.height.equalTo(AccountManagerBaseUI.Header.imageSize)
        }

        titleLabel.snp.makeConstraints { make in
            make.left.equalToSuperview()
            make.right.equalToSuperview()
            make.top.equalTo(logoView.snp.bottom).offset(AccountManagerBaseUI.Header.titleMarginTop)
        }

        descLabel.snp.makeConstraints { make in
            make.left.equalToSuperview()
            make.right.equalToSuperview()
            make.top.equalTo(titleLabel.snp.bottom).offset(AccountManagerBaseUI.Header.titleMarginTop)
        }

        borderView.snp.makeConstraints { make in
            make.width.equalTo(AccountManagerBaseUI.Header.borderViewWidth)
            make.height.equalTo(1)
            make.centerX.equalToSuperview()
            make.top.equalTo(descLabel.snp.bottom).offset(AccountManagerBaseUI.Header.titleMarginTop)
        }
    }

    lazy var logoView: UIImageView = {
        let logoView = UIImageView(image: .upgradeLogo)
        logoView.contentMode = .scaleAspectFit
        return logoView
    }()

    lazy var titleLabel: UILabel = {
        let titleLabel = UILabel()
        titleLabel.text = AccountManagerEditedHeader.titleText
        titleLabel.font = AccountManagerBaseUI.Header.titleFont
        titleLabel.textColor = .textColorPrimary
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        return titleLabel
    }()

    lazy var descLabel: UILabel = {
        let descLabel = UILabel()
        descLabel.text = AccountManagerEditedHeader.descText
        descLabel.font = AccountManagerBaseUI.Header.editDescFont
        descLabel.textColor = .placeholderText
        descLabel.textAlignment = .center
        descLabel.numberOfLines = 0
        return descLabel
    }()

    lazy var borderView: UIView = {
        let borderView = UIView()
        borderView.backgroundColor = .componentStroke
        return borderView
    }()
}
