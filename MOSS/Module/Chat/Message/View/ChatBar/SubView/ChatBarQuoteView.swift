//
//  ChatBarQuoteView.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit
import MossKit

class ChatBarQuoteView: BaseView {

    override func setupSubviews() {
        addSubview(quoteLabel)
        addSubview(closeButton)
    }

    override func buildConstraints() {
        let offset = ChatMessageBaseUI.ChatBar.quoteLROffset
        closeButton.snp.makeConstraints { make in
            make.width.height.equalTo(ChatMessageBaseUI.ChatBar.quoteCloseWH)
            make.centerY.equalToSuperview()
            make.right.equalToSuperview().inset(offset)
        }
        quoteLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.left.equalToSuperview().offset(offset)
            make.right.equalTo(closeButton.snp.left).offset(-offset)
        }
    }

    lazy var quoteLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodySmall)
        label.textColor = .textColorPrimary
        label.numberOfLines = 2
        label.textAlignment = .left
        label.lineBreakMode = .byTruncatingTail
        return label
    }()

    lazy var closeButton: CustomButton = {
        let button = CustomButton()
        button.image = .inputQuoteClose24
        return button
    }()
}
