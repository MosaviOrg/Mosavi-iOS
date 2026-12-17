//
//  AccountManagerHeaderView.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit
import MossKit

/// Header view of the account management page
class AccountManagerHeaderView: BaseTableViewCell {
    private static let titleText = "multi_account_switch_desc".localized

    static func cellHeight(viewWidth width: CGFloat) -> CGFloat {
        var height = 0.0
        height += AccountManagerBaseUI.Header.imageSize
        height += AccountManagerBaseUI.Header.titleMarginTop
        let text = titleText
        let font = AccountManagerBaseUI.Header.titleFont
        let textHeight = text.height(ofFont: font, maxWidth: width)
        height += textHeight
        height += AccountManagerBaseUI.Header.titleMarginBottom
        return ceil(height)
    }

    override func setupSubviews() {
        contentView.addSubview(logoView)
        contentView.addSubview(titleLabel)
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

        borderView.snp.makeConstraints { make in
            make.width.equalTo(AccountManagerBaseUI.Header.borderViewWidth)
            make.height.equalTo(1)
            make.centerX.equalToSuperview()
            make.bottom.equalToSuperview().offset(-AccountManagerBaseUI.Header.titleMarginBottom / 2)
        }
    }

    lazy var logoView: UIImageView = {
        let logoView = UIImageView(image: .upgradeLogo)
        logoView.contentMode = .scaleAspectFit

        return logoView
    }()

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = AccountManagerHeaderView.titleText
        label.font = AccountManagerBaseUI.Header.titleFont
        label.numberOfLines = 0  // Supports multiple lines
        label.textAlignment = .center
        label.textColor = .textColorPrimary
        return label
    }()

    /// border
    lazy var borderView: UIView = {
        let view = UIView()
        view.backgroundColor = .componentStroke
        return view
    }()
}
