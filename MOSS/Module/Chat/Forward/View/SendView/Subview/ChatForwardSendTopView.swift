//
//  ChatForwardSendTopView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class ChatForwardSendTopView: BaseView {

    override func setupSubviews() {
        addSubview(titleLabel)
    }

    override func buildConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(10)
            make.left.equalToSuperview().offset(20)
        }
    }

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "se_confirm_sheet_title".localized
        label.font = .pingFangSemibold(ofSize: .titleSmall)
        label.textColor = .textColorPrimary
        return label
    }()
}
