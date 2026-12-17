//
//  ChatForwardSendBottomView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class ChatForwardSendBottomView: BaseView {

    var cancelAction: (() -> Void)?
    var sendAction: (() -> Void)?

    @objc private func cancelButtonAction() {
        cancelAction?()
    }

    @objc private func saveButtonAction() {
        sendAction?()
    }

    // MARK: - UI

    override func setupSubviews() {
        addSubview(cancelButton)
        addSubview(sendButton)
    }

    let lrPadding: CGFloat = 20
    let offset: CGFloat = 14
    override func buildConstraints() {
        cancelButton.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(lrPadding)
            make.centerY.equalToSuperview()
            make.height.equalTo(40.0)
            make.width.equalToSuperview().multipliedBy(0.5).offset(-lrPadding - offset)
        }
        sendButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-lrPadding)
            make.centerY.equalToSuperview()
            make.height.equalTo(40.0)
            make.width.equalTo(cancelButton)
        }
    }

    lazy var cancelButton: VariantButton = {
        let button = VariantButton(.neutral)
        button.setTitle("universal_cancel_button".localized, for: .normal)
        button.addTarget(self, action: #selector(cancelButtonAction), for: .touchUpInside)
        return button
    }()

    lazy var sendButton: VariantButton = {
        let button = VariantButton(.primary)
        button.setTitle("universal_send_button".localized, for: .normal)
        button.addTarget(self, action: #selector(saveButtonAction), for: .touchUpInside)
        return button
    }()
}
